#!/usr/bin/env python3
"""Two-account (+outsider) live E2E against production Firebase.

Creates three temporary example.com accounts, exercises listing ->
apply -> accept -> chat -> complete -> rate, group capacity + group
chat, notifications and the denial paths, then deletes every doc and
account it created. Prints PASS/FAIL per check and any residue.
Run: python3 scripts/e2e_two_account.py
First run 2026-12-25: 38/39, found capacity was client-only; rules
fixed and rerun 39/39 with no residue.
"""
import json, re, secrets, string, time, urllib.request, urllib.error
from datetime import datetime, timedelta, timezone
from pathlib import Path

src = Path(__file__).resolve().parent.parent.joinpath('lib/core/firebase_options.dart').read_text()
API_KEY = re.findall(r"apiKey: '([^']+)'", src)[1]  # web key, never printed
PROJECT = 'paylas-yardimlasma'
FS = f'https://firestore.googleapis.com/v1/projects/{PROJECT}/databases/(default)/documents'
REF = {'Referer': 'https://paylas-yardimlasma.web.app/', 'Content-Type': 'application/json'}
results = []
created = []  # (actor_key, path) for cleanup, delete in reverse
users = {}

def check(name, cond, detail=''):
    results.append((name, bool(cond), detail))
    print(('PASS' if cond else 'FAIL'), name, detail)

def http(method, url, body=None, token=None):
    req = urllib.request.Request(url, method=method,
        data=json.dumps(body).encode() if body is not None else None,
        headers={**REF, **({'Authorization': f'Bearer {token}'} if token else {})})
    try:
        with urllib.request.urlopen(req, timeout=30) as r:
            return r.status, json.loads(r.read() or b'{}')
    except urllib.error.HTTPError as e:
        try: return e.code, json.loads(e.read() or b'{}')
        except Exception: return e.code, {}

def enc(v):
    if v is None: return {'nullValue': None}
    if isinstance(v, bool): return {'booleanValue': v}
    if isinstance(v, int): return {'integerValue': str(v)}
    if isinstance(v, float): return {'doubleValue': v}
    if isinstance(v, list): return {'arrayValue': {'values': [enc(x) for x in v]}}
    return {'stringValue': str(v)}

def doc_body(fields): return {'fields': {k: enc(v) for k, v in fields.items()}}

def set_doc(actor, path, fields, track=True):
    st, _ = http('PATCH', f'{FS}/{path}', doc_body(fields), users[actor]['token'])
    if track and st == 200: created.append((actor, path))
    return st

def update_doc(actor, path, fields):
    mask = '&'.join(f'updateMask.fieldPaths={k}' for k in fields)
    st, _ = http('PATCH', f'{FS}/{path}?{mask}', doc_body(fields), users[actor]['token'])
    return st

def get_doc(actor, path):
    return http('GET', f'{FS}/{path}', token=users[actor]['token'])

def delete_doc(actor, path):
    st, _ = http('DELETE', f'{FS}/{path}', token=users[actor]['token'])
    return st

def notify(actor, recipient_uid, nid, fields):
    # server timestamp via commit transform (rules require createdAt == request.time)
    body = {'writes': [{
        'update': {'name': f'projects/{PROJECT}/databases/(default)/documents/users/{recipient_uid}/notifications/{nid}',
                   'fields': {k: enc(v) for k, v in fields.items()}},
        'updateTransforms': [{'fieldPath': 'createdAt', 'setToServerValue': 'REQUEST_TIME'}],
    }]}
    st, _ = http('POST', f'{FS}:commit', body, users[actor]['token'])
    return st

def now_iso(days=0):
    return (datetime.now(timezone.utc) + timedelta(days=days)).strftime('%Y-%m-%dT%H:%M:%S.000Z')

ts = int(time.time())
pw = ''.join(secrets.choice(string.ascii_letters + string.digits) for _ in range(24)) + 'Aa1!'
try:
    for key, name in [('A', 'E2E Owner'), ('B', 'E2E Helper'), ('C', 'E2E Outsider')]:
        email = f'e2e-{ts}-{key.lower()}@example.com'
        st, r = http('POST', f'https://identitytoolkit.googleapis.com/v1/accounts:signUp?key={API_KEY}',
                     {'email': email, 'password': pw, 'returnSecureToken': True})
        assert st == 200, (key, st, r.get('error', {}).get('message'))
        users[key] = {'uid': r['localId'], 'token': r['idToken'], 'name': name, 'email': email}
    check('3 temp accounts created (owner/helper/outsider)', len(users) == 3)

    for key in 'ABC':
        u = users[key]
        st = set_doc(key, f"users/{u['uid']}", {
            'name': u['name'], 'photoUrl': '', 'skills': ['grocery_shopping'], 'bio': 'e2e',
            'languages': ['en', 'tr'], 'locationLabel': 'Eindhoven', 'countryCode': 'NL',
            'city': 'Eindhoven', 'latitude': 51.44, 'longitude': 5.48, 'rating': 0.0,
            'helpGiven': 0, 'helpReceived': 0, 'emailVerified': False, 'createdAt': now_iso()})
        check(f'public profile {key}', st == 200, f'http {st}')
        st = set_doc(key, f"users/{u['uid']}/private/contact", {'email': u['email']})
        check(f'private contact {key}', st == 200, f'http {st}')

    st, _ = get_doc('B', f"users/{users['A']['uid']}/private/contact")
    check('outsider cannot read private contact', st == 403, f'http {st}')

    # --- one-to-one flow ---
    req1 = f'e2e{ts}req1'
    st = set_doc('A', f'requests/{req1}', {
        'ownerId': users['A']['uid'], 'ownerName': 'E2E Owner', 'ownerVerified': False,
        'title': 'E2E groceries help', 'description': 'two-account e2e test listing',
        'offerCategory': 'food', 'subcategory': 'grocery_shopping', 'kind': 'request',
        'status': 'open', 'locationLabel': 'Eindhoven', 'countryCode': 'NL', 'city': 'Eindhoven',
        'latitude': 51.44, 'longitude': 5.48, 'rewardNote': 'coffee', 'createdAt': now_iso(),
        'expiresAt': now_iso(14), 'capacity': 1, 'eventAt': None,
        'participants': [users['A']['uid']]})
    check('A creates request listing', st == 200, f'http {st}')

    app1 = f"{req1}_{users['B']['uid']}"
    st = set_doc('B', f'applications/{app1}', {
        'requestId': req1, 'ownerId': users['A']['uid'], 'applicantId': users['B']['uid'],
        'status': 'pending', 'createdAt': now_iso()})
    check('B applies', st == 200, f'http {st}')

    st = notify('B', users['A']['uid'], f'e2e{ts}n1', {
        'type': 'application_received', 'actorId': users['B']['uid'], 'actorName': 'E2E Helper',
        'listingId': req1, 'listingTitle': 'E2E groceries help', 'applicationId': app1,
        'stars': 0, 'read': False})
    if st == 200: created.append(('A', f"users/{users['A']['uid']}/notifications/e2e{ts}n1"))
    check('B->A application_received notification', st == 200, f'http {st}')

    st = update_doc('B', f'applications/{app1}', {'status': 'active'})
    check('B cannot self-accept', st == 403, f'http {st}')

    st, _ = get_doc('C', f'applications/{app1}')
    check('outsider cannot read application', st == 403, f'http {st}')

    st = update_doc('A', f'applications/{app1}', {'status': 'active'})
    check('A accepts B', st == 200, f'http {st}')
    st = update_doc('A', f'requests/{req1}', {'participants': [users['A']['uid'], users['B']['uid']]})
    check('A adds B to participants', st == 200, f'http {st}')

    msg1 = f'e2e{ts}m1'
    st = set_doc('B', f'applications/{app1}/messages/{msg1}', {
        'applicationId': app1, 'senderId': users['B']['uid'], 'senderName': '',
        'text': 'Merhaba, yardim edebilirim', 'createdAt': now_iso(), 'read': False})
    check('B sends chat message', st == 200, f'http {st}')
    st, r = get_doc('A', f'applications/{app1}/messages/{msg1}')
    check('A reads chat message', st == 200 and 'Merhaba' in json.dumps(r), f'http {st}')
    st, _ = get_doc('C', f'applications/{app1}/messages/{msg1}')
    check('outsider cannot read chat', st == 403, f'http {st}')
    st = set_doc('C', f'applications/{app1}/messages/e2e{ts}mx', {
        'applicationId': app1, 'senderId': users['C']['uid'], 'senderName': '',
        'text': 'intrude', 'createdAt': now_iso(), 'read': False}, track=False)
    check('outsider cannot send chat', st == 403, f'http {st}')

    st = update_doc('B', f'applications/{app1}', {'status': 'completed'})
    check('B completes connection', st == 200, f'http {st}')

    for actor, other, stars in [('B', 'A', 5), ('A', 'B', 4)]:
        rid = f"{app1}_{users[actor]['uid']}"
        st = set_doc(actor, f'ratings/{rid}', {
            'applicationId': app1, 'requestId': req1, 'fromUid': users[actor]['uid'],
            'toUid': users[other]['uid'], 'stars': stars, 'comment': 'e2e comment',
            'createdAt': now_iso()})
        check(f'{actor} rates {other} with comment', st == 200, f'http {st}')
    rid_self = f"{app1}_{users['A']['uid']}_self"
    st = set_doc('A', f'ratings/{rid_self}', {
        'applicationId': app1, 'requestId': req1, 'fromUid': users['A']['uid'],
        'toUid': users['A']['uid'], 'stars': 5, 'comment': '', 'createdAt': now_iso()}, track=False)
    check('self-rating denied', st == 403, f'http {st}')

    # --- group flow, capacity 1 accepted participant ---
    req2 = f'e2e{ts}grp'
    st = set_doc('A', f'requests/{req2}', {
        'ownerId': users['A']['uid'], 'ownerName': 'E2E Owner', 'ownerVerified': False,
        'title': 'E2E walking group', 'description': 'group e2e', 'offerCategory': 'social',
        'subcategory': 'walking_buddy', 'kind': 'offer', 'status': 'open',
        'locationLabel': 'Eindhoven', 'countryCode': 'NL', 'city': 'Eindhoven',
        'latitude': 51.44, 'longitude': 5.48, 'rewardNote': '', 'createdAt': now_iso(),
        'expiresAt': now_iso(30), 'capacity': 1, 'eventAt': now_iso(2),
        'participants': [users['A']['uid']]})
    # capacity 1 = one-to-one in model; use capacity 2 semantics check separately below
    check('A creates group listing (capacity field)', st == 200, f'http {st}')
    st = update_doc('A', f'requests/{req2}', {'capacity': 2})
    check('A sets group capacity 2', st == 200, f'http {st}')

    app2 = f"{req2}_{users['B']['uid']}"
    st = set_doc('B', f'applications/{app2}', {
        'requestId': req2, 'ownerId': users['A']['uid'], 'applicantId': users['B']['uid'],
        'status': 'pending', 'createdAt': now_iso()})
    check('B applies to group', st == 200, f'http {st}')
    st = update_doc('A', f'applications/{app2}', {'status': 'active'})
    check('A accepts B into group', st == 200, f'http {st}')
    st = update_doc('A', f'requests/{req2}', {'participants': [users['A']['uid'], users['B']['uid']]})
    check('group participants updated', st == 200, f'http {st}')

    gm1 = f'e2e{ts}g1'
    st = set_doc('B', f'requests/{req2}/groupMessages/{gm1}', {
        'applicationId': req2, 'senderId': users['B']['uid'], 'senderName': 'E2E Helper',
        'text': 'Pazar gorusuruz', 'createdAt': now_iso(), 'read': False})
    check('B sends group message', st == 200, f'http {st}')
    st, r = get_doc('A', f'requests/{req2}/groupMessages/{gm1}')
    check('A reads group message', st == 200 and 'Pazar' in json.dumps(r), f'http {st}')
    st, _ = get_doc('C', f'requests/{req2}/groupMessages/{gm1}')
    check('outsider cannot read group chat', st == 403, f'http {st}')
    st = set_doc('C', f'requests/{req2}/groupMessages/e2e{ts}gx', {
        'applicationId': req2, 'senderId': users['C']['uid'], 'senderName': 'E2E Outsider',
        'text': 'intrude', 'createdAt': now_iso(), 'read': False}, track=False)
    check('outsider cannot send group message', st == 403, f'http {st}')

    # capacity overflow via API: capacity 2, already 1 accepted; second accept = 2 accepted (at limit), third would overflow.
    app3 = f"{req2}_{users['C']['uid']}"
    st = set_doc('C', f'applications/{app3}', {
        'requestId': req2, 'ownerId': users['A']['uid'], 'applicantId': users['C']['uid'],
        'status': 'pending', 'createdAt': now_iso()})
    check('C applies to group', st == 200, f'http {st}')
    st = update_doc('A', f'applications/{app3}', {'status': 'active'})
    check('A accepts C (2nd participant, at capacity)', st == 200, f'http {st}')
    st = update_doc('A', f'requests/{req2}',
                    {'participants': [users['A']['uid'], users['B']['uid'], users['C']['uid']]})
    check('participants = owner + capacity', st == 200, f'http {st}')
    # overflow probe: fake 4th participant uid in list
    st = update_doc('A', f'requests/{req2}',
                    {'participants': [users['A']['uid'], users['B']['uid'], users['C']['uid'], 'fake-uid-overflow']})
    check('RULE GAP PROBE: participants beyond capacity+1', st != 200,
          f'http {st} (200 = rules do not enforce capacity)')

    # --- expiry self-notification ---
    exp_id = f'exp_{req1}_123'
    st = notify('A', users['A']['uid'], exp_id, {
        'type': 'listing_expired', 'actorId': users['A']['uid'], 'actorName': 'E2E Owner',
        'listingId': req1, 'listingTitle': 'E2E groceries help', 'applicationId': '',
        'stars': 0, 'read': False})
    if st == 200: created.append(('A', f"users/{users['A']['uid']}/notifications/{exp_id}"))
    check('owner listing_expired self-notification', st == 200, f'http {st}')
    st = notify('A', users['A']['uid'], f'e2e{ts}nbad', {
        'type': 'message_received', 'actorId': users['A']['uid'], 'actorName': 'E2E Owner',
        'listingId': req1, 'listingTitle': 'x', 'applicationId': '', 'stars': 0, 'read': False})
    check('self-notification other type denied', st == 403, f'http {st}')
    st, _ = get_doc('B', f"users/{users['A']['uid']}/notifications/{exp_id}")
    check('other user cannot read A notifications', st == 403, f'http {st}')

    # --- approximate-coordinate + profile field rules ---
    req_precise = f'e2e{ts}precise'
    st = set_doc('A', f'requests/{req_precise}', {
        'ownerId': users['A']['uid'], 'ownerName': 'E2E Owner', 'ownerVerified': False,
        'title': 'Precise coords', 'description': 'x', 'offerCategory': 'other',
        'subcategory': '', 'kind': 'request', 'status': 'open',
        'locationLabel': 'Eindhoven', 'countryCode': 'NL', 'city': 'Eindhoven',
        'latitude': 51.4416, 'longitude': 5.4697, 'rewardNote': '',
        'createdAt': now_iso(), 'expiresAt': now_iso(7), 'capacity': 1,
        'eventAt': None, 'participants': [users['A']['uid']]}, track=False)
    check('precise coordinates denied', st == 403, f'http {st}')
    st = update_doc('A', f"users/{users['A']['uid']}", {'latitude': 51.4416})
    check('precise profile coordinates denied', st == 403, f'http {st}')
    st = update_doc('A', f"users/{users['A']['uid']}", {'bio': 'x' * 241})
    check('oversize bio denied', st == 403, f'http {st}')

    # --- listing photo rules ---
    st = set_doc('A', f'listingPhotos/{req1}', track=False, fields={
        'ownerId': users['A']['uid'], 'data': 'aGVsbG8='})
    check('owner sets listing photo', st == 200, f'http {st}')
    st, _ = get_doc('B', f'listingPhotos/{req1}')
    check('signed-in user reads photo', st == 200, f'http {st}')
    st = set_doc('B', f'listingPhotos/{req1}', {
        'ownerId': users['B']['uid'], 'data': 'aGVsbG8='})
    check('non-owner cannot overwrite photo', st == 403, f'http {st}')
    st = set_doc('A', f'listingPhotos/{req1}', track=False, fields={
        'ownerId': users['A']['uid'], 'data': 'x' * 400001})
    check('oversize photo denied', st == 403, f'http {st}')
    st = delete_doc('B', f'listingPhotos/{req1}')
    check('non-owner cannot delete photo', st == 403, f'http {st}')
    st = delete_doc('A', f'listingPhotos/{req1}')
    check('owner deletes photo', st == 200, f'http {st}')

    # --- group phase 2: waitlist, rsvp, removal, new notification types ---
    # Group is full (capacity 2, B+C accepted). A second group with
    # capacity 1: B accepted, C waitlists, B removed, C promoted.
    req3 = f'e2e{ts}grp2'
    st = set_doc('A', f'requests/{req3}', {
        'ownerId': users['A']['uid'], 'ownerName': 'E2E Owner', 'ownerVerified': False,
        'title': 'E2E small group', 'description': 'waitlist e2e', 'offerCategory': 'social',
        'subcategory': 'walking_buddy', 'kind': 'offer', 'status': 'open',
        'locationLabel': 'Eindhoven', 'countryCode': 'NL', 'city': 'Eindhoven',
        'latitude': 51.44, 'longitude': 5.48, 'rewardNote': '', 'createdAt': now_iso(),
        'expiresAt': now_iso(30), 'capacity': 2, 'eventAt': now_iso(1),
        'participants': [users['A']['uid']]})
    check('A creates small group', st == 200, f'http {st}')
    appB = f"{req3}_{users['B']['uid']}"
    set_doc('B', f'applications/{appB}', {
        'requestId': req3, 'ownerId': users['A']['uid'], 'applicantId': users['B']['uid'],
        'status': 'pending', 'rsvp': '', 'createdAt': now_iso()})
    st = update_doc('A', f'applications/{appB}', {'status': 'active'})
    check('A accepts B into small group', st == 200, f'http {st}')
    update_doc('A', f'requests/{req3}', {'participants': [users['A']['uid'], users['B']['uid']]})
    st = update_doc('B', f'applications/{appB}', {'rsvp': 'yes'})
    check('B RSVPs yes', st == 200, f'http {st}')
    st = update_doc('A', f'applications/{appB}', {'rsvp': 'no'})
    check('owner cannot change B RSVP', st == 403, f'http {st}')
    appC = f"{req3}_{users['C']['uid']}"
    st = set_doc('C', f'applications/{appC}', {
        'requestId': req3, 'ownerId': users['A']['uid'], 'applicantId': users['C']['uid'],
        'status': 'waitlisted', 'rsvp': '', 'createdAt': now_iso()})
    check('C joins waitlist', st == 200, f'http {st}')
    st = update_doc('C', f'applications/{appC}', {'status': 'active'})
    check('waitlisted C cannot self-promote', st == 403, f'http {st}')
    st = update_doc('A', f'applications/{appB}', {'status': 'removed'})
    check('A removes B from group', st == 200, f'http {st}')
    update_doc('A', f'requests/{req3}', {'participants': [users['A']['uid']]})
    st = notify('A', users['B']['uid'], f'e2e{ts}nrem', {
        'type': 'participant_removed', 'actorId': users['A']['uid'], 'actorName': 'E2E Owner',
        'listingId': req3, 'listingTitle': 'E2E small group', 'applicationId': appB,
        'stars': 0, 'read': False})
    if st == 200: created.append(('B', f"users/{users['B']['uid']}/notifications/e2e{ts}nrem"))
    check('participant_removed notification', st == 200, f'http {st}')
    st = update_doc('A', f'applications/{appC}', {'status': 'active'})
    check('A promotes waitlisted C', st == 200, f'http {st}')
    update_doc('A', f'requests/{req3}', {'participants': [users['A']['uid'], users['C']['uid']]})
    st = notify('C', users['A']['uid'], f'e2e{ts}ngm', {
        'type': 'group_message', 'actorId': users['C']['uid'], 'actorName': 'E2E Outsider',
        'listingId': req3, 'listingTitle': 'E2E small group', 'applicationId': '',
        'stars': 0, 'read': False})
    if st == 200: created.append(('A', f"users/{users['A']['uid']}/notifications/e2e{ts}ngm"))
    check('group_message notification', st == 200, f'http {st}')
    st = notify('A', users['A']['uid'], f'rem_{req3}_1', {
        'type': 'event_reminder', 'actorId': users['A']['uid'], 'actorName': 'E2E Owner',
        'listingId': req3, 'listingTitle': 'E2E small group', 'applicationId': '',
        'stars': 0, 'read': False})
    if st == 200: created.append(('A', f"users/{users['A']['uid']}/notifications/rem_{req3}_1"))
    check('event_reminder self-notification', st == 200, f'http {st}')
    st = update_doc('A', f'requests/{req3}', {'status': 'closed'})
    check('A cancels event (close listing)', st == 200, f'http {st}')
    st = notify('A', users['C']['uid'], f'e2e{ts}ncancel', {
        'type': 'event_cancelled', 'actorId': users['A']['uid'], 'actorName': 'E2E Owner',
        'listingId': req3, 'listingTitle': 'E2E small group', 'applicationId': '',
        'stars': 0, 'read': False})
    if st == 200: created.append(('C', f"users/{users['C']['uid']}/notifications/e2e{ts}ncancel"))
    check('event_cancelled notification', st == 200, f'http {st}')
    st = notify('A', users['C']['uid'], f'e2e{ts}ndone', {
        'type': 'event_completed', 'actorId': users['A']['uid'], 'actorName': 'E2E Owner',
        'listingId': req3, 'listingTitle': 'E2E small group', 'applicationId': appC,
        'stars': 0, 'read': False})
    if st == 200: created.append(('C', f"users/{users['C']['uid']}/notifications/e2e{ts}ndone"))
    check('event_completed notification', st == 200, f'http {st}')

    # --- selection flow: chat with several, then select ---
    req4 = f'e2e{ts}sel'
    st = set_doc('A', f'requests/{req4}', {
        'ownerId': users['A']['uid'], 'ownerName': 'E2E Owner', 'ownerVerified': False,
        'title': 'E2E selection listing', 'description': 'selection e2e',
        'offerCategory': 'food', 'subcategory': 'home_cooking', 'kind': 'offer',
        'status': 'open', 'locationLabel': 'Eindhoven', 'countryCode': 'NL', 'city': 'Eindhoven',
        'latitude': 51.44, 'longitude': 5.48, 'rewardNote': '', 'createdAt': now_iso(),
        'expiresAt': now_iso(14), 'capacity': 1, 'eventAt': None,
        'participants': [users['A']['uid']]})
    check('A creates selection listing', st == 200, f'http {st}')
    appB4 = f"{req4}_{users['B']['uid']}"
    st = set_doc('B', f'applications/{appB4}', {
        'requestId': req4, 'ownerId': users['A']['uid'], 'applicantId': users['B']['uid'],
        'status': 'pending', 'intro': 'Saturday works for me', 'createdAt': now_iso()})
    check('B applies with intro', st == 200, f'http {st}')
    appC4 = f"{req4}_{users['C']['uid']}"
    st = set_doc('C', f'applications/{appC4}', {
        'requestId': req4, 'ownerId': users['A']['uid'], 'applicantId': users['C']['uid'],
        'status': 'pending', 'intro': 'x' * 281, 'createdAt': now_iso()}, track=False)
    check('oversize intro denied', st == 403, f'http {st}')
    st = set_doc('C', f'applications/{appC4}', {
        'requestId': req4, 'ownerId': users['A']['uid'], 'applicantId': users['C']['uid'],
        'status': 'pending', 'intro': 'I can help too', 'createdAt': now_iso()})
    check('C applies with intro', st == 200, f'http {st}')
    st = set_doc('C', f'applications/{appC4}/messages/e2e{ts}mp', {
        'applicationId': appC4, 'senderId': users['C']['uid'], 'senderName': '',
        'text': 'too early', 'createdAt': now_iso(), 'read': False}, track=False)
    check('pending applicant cannot chat yet', st == 403, f'http {st}')
    st = update_doc('B', f'applications/{appB4}', {'status': 'chatting'})
    check('applicant cannot start own chat', st == 403, f'http {st}')
    st = update_doc('A', f'applications/{appB4}', {'status': 'chatting'})
    check('owner starts chat with B', st == 200, f'http {st}')
    st = notify('A', users['B']['uid'], f'e2e{ts}nchat', {
        'type': 'chat_started', 'actorId': users['A']['uid'], 'actorName': 'E2E Owner',
        'listingId': req4, 'listingTitle': 'E2E selection listing', 'applicationId': appB4,
        'stars': 0, 'read': False})
    if st == 200: created.append(('B', f"users/{users['B']['uid']}/notifications/e2e{ts}nchat"))
    check('chat_started notification', st == 200, f'http {st}')
    st = set_doc('B', f'applications/{appB4}/messages/e2e{ts}mc', {
        'applicationId': appB4, 'senderId': users['B']['uid'], 'senderName': '',
        'text': 'Hello, Saturday 10:00?', 'createdAt': now_iso(), 'read': False})
    check('B chats while chatting', st == 200, f'http {st}')
    st = update_doc('A', f'applications/{appB4}', {'status': 'active'})
    check('owner selects B', st == 200, f'http {st}')
    update_doc('A', f'requests/{req4}', {'participants': [users['A']['uid'], users['B']['uid']]})
    st = update_doc('A', f'applications/{appC4}', {'status': 'waitlisted'})
    check('owner moves C to waitlist when full', st == 200, f'http {st}')
    st = notify('A', users['C']['uid'], f'e2e{ts}nns', {
        'type': 'not_selected', 'actorId': users['A']['uid'], 'actorName': 'E2E Owner',
        'listingId': req4, 'listingTitle': 'E2E selection listing', 'applicationId': appC4,
        'stars': 0, 'read': False})
    if st == 200: created.append(('C', f"users/{users['C']['uid']}/notifications/e2e{ts}nns"))
    check('not_selected notification', st == 200, f'http {st}')
    st = update_doc('A', f'applications/{appB4}', {'status': 'removed'})
    check('owner removes selected B (spot opens)', st == 200, f'http {st}')
    update_doc('A', f'requests/{req4}', {'participants': [users['A']['uid']]})
    st = notify('A', users['C']['uid'], f'e2e{ts}nspot', {
        'type': 'spot_opened', 'actorId': users['A']['uid'], 'actorName': 'E2E Owner',
        'listingId': req4, 'listingTitle': 'E2E selection listing', 'applicationId': appC4,
        'stars': 0, 'read': False})
    if st == 200: created.append(('C', f"users/{users['C']['uid']}/notifications/e2e{ts}nspot"))
    check('spot_opened notification', st == 200, f'http {st}')
    st = update_doc('A', f'applications/{appC4}', {'status': 'chatting'})
    check('owner chats with waitlisted C after spot opens', st == 200, f'http {st}')

    # --- withdraw / reapply / block / closing notifications ---
    st = update_doc('C', f'applications/{appC4}', {'status': 'withdrawn'})
    check('applicant withdraws from chatting', st == 200, f'http {st}')
    st = notify('C', users['A']['uid'], f'e2e{ts}nwd', {
        'type': 'applicant_withdrawn', 'actorId': users['C']['uid'], 'actorName': 'E2E Third',
        'listingId': req4, 'listingTitle': 'E2E selection listing', 'applicationId': appC4,
        'stars': 0, 'read': False})
    if st == 200: created.append(('A', f"users/{users['A']['uid']}/notifications/e2e{ts}nwd"))
    check('applicant_withdrawn notification', st == 200, f'http {st}')
    st = update_doc('B', f'applications/{appC4}', {'status': 'withdrawn'})
    check('outsider cannot withdraw someone else', st == 403, f'http {st}')
    st = update_doc('C', f'applications/{appC4}', {'status': 'pending', 'intro': 'Back again'})
    check('applicant re-applies after withdraw', st == 200, f'http {st}')
    st = update_doc('A', f'applications/{appC4}', {'status': 'chatting'})
    check('owner chats again after re-apply', st == 200, f'http {st}')
    st = set_doc('A', f"users/{users['A']['uid']}/blocks/{users['C']['uid']}",
                 {'name': 'E2E Third', 'createdAt': now_iso()})
    check('A blocks C', st == 200, f'http {st}')
    st = set_doc('C', f'applications/{appC4}/messages/e2e{ts}mblocked', {
        'applicationId': appC4, 'senderId': users['C']['uid'], 'senderName': '',
        'text': 'still here?', 'createdAt': now_iso(), 'read': False}, track=False)
    check('blocked user cannot message blocker', st == 403, f'http {st}')
    st = set_doc('A', f'applications/{appC4}/messages/e2e{ts}mblocked2', {
        'applicationId': appC4, 'senderId': users['A']['uid'], 'senderName': '',
        'text': 'blocked thread', 'createdAt': now_iso(), 'read': False}, track=False)
    check('blocker cannot message blocked user either', st == 403, f'http {st}')
    st = delete_doc('A', f"users/{users['A']['uid']}/blocks/{users['C']['uid']}")
    check('A unblocks C', st == 200, f'http {st}')
    st = set_doc('C', f'applications/{appC4}/messages/e2e{ts}munblocked', {
        'applicationId': appC4, 'senderId': users['C']['uid'], 'senderName': '',
        'text': 'thanks for unblocking', 'createdAt': now_iso(), 'read': False})
    check('unblocked user can message again', st == 200, f'http {st}')
    st = notify('A', users['C']['uid'], f'e2e{ts}nclosed', {
        'type': 'listing_closed', 'actorId': users['A']['uid'], 'actorName': 'E2E Owner',
        'listingId': req4, 'listingTitle': 'E2E selection listing', 'applicationId': appC4,
        'stars': 0, 'read': False})
    if st == 200: created.append(('C', f"users/{users['C']['uid']}/notifications/e2e{ts}nclosed"))
    check('listing_closed notification', st == 200, f'http {st}')
    st = set_doc('C', f'reports/e2e{ts}photorep', {
        'listingId': req4, 'ownerId': users['A']['uid'], 'reporterId': users['C']['uid'],
        'reason': 'photo', 'status': 'open', 'createdAt': now_iso()})
    check('photo report filed', st == 200, f'http {st}')

    # Personal state: favorites + read markers are owner-only.
    fav = f"users/{users['B']['uid']}/favorites/{req4}"
    st = set_doc('B', fav, {'createdAt': now_iso()})
    check('B favorites a listing', st == 200, f'http {st}')
    st, _ = get_doc('A', fav)
    check('others cannot read favorites', st == 403, f'http {st}')
    st = set_doc('A', fav, {'createdAt': now_iso()}, track=False)
    check('others cannot write favorites', st == 403, f'http {st}')
    rs = f"users/{users['B']['uid']}/readState/{appC4}"
    st = set_doc('B', rs, {'lastReadAt': now_iso()})
    check('B writes read marker', st == 200, f'http {st}')
    st, _ = get_doc('A', rs)
    check('others cannot read read markers', st == 403, f'http {st}')
    st = notify('A', users['A']['uid'], f'e2e{ts}nrepub', {
        'type': 'listing_republished', 'actorId': users['A']['uid'],
        'actorName': 'E2E Owner', 'listingId': req4,
        'listingTitle': 'E2E selection listing', 'applicationId': '',
        'stars': 0, 'read': False})
    if st == 200: created.append(('A', f"users/{users['A']['uid']}/notifications/e2e{ts}nrepub"))
    check('listing_republished self notification', st == 200, f'http {st}')

    # Moderation: reports are admin-only, nobody can self-grant admin
    # or ban others. (Admin happy path needs a console-created
    # admins/{uid} doc, so only the denials are provable here.)
    rep = f'e2e{ts}report'
    st = set_doc('C', f'reports/{rep}', {
        'listingId': req3, 'ownerId': users['A']['uid'],
        'reporterId': users['C']['uid'], 'reason': 'spam',
        'status': 'open', 'createdAt': now_iso()})
    check('C files a report', st == 200, f'http {st}')
    st, _ = get_doc('A', f'reports/{rep}')
    check('non-admin cannot read reports', st == 403, f'http {st}')
    st = update_doc('A', f'reports/{rep}', {'status': 'dismissed'})
    check('non-admin cannot resolve reports', st == 403, f'http {st}')
    st = set_doc('A', f"admins/{users['A']['uid']}", {'note': 'me'}, track=False)
    check('cannot self-grant admin', st == 403, f'http {st}')
    st = set_doc('A', f"banned/{users['B']['uid']}", {'name': 'x'}, track=False)
    check('non-admin cannot ban', st == 403, f'http {st}')
    st, _ = get_doc('B', f"banned/{users['B']['uid']}")
    check('own ban doc readable (absent=404)', st == 404, f'http {st}')

finally:
    residue = []
    for actor, path in reversed(created):
        if actor not in users: continue
        st, _ = http('DELETE', f'{FS}/{path}', token=users[actor]['token'])
        if st not in (200, 404): residue.append((path, st))
    for key, u in users.items():
        st, _ = http('POST', f'https://identitytoolkit.googleapis.com/v1/accounts:delete?key={API_KEY}',
                     {'idToken': u['token']})
        print('cleanup auth', key, st)
    print('RESIDUE', residue if residue else 'none')
    passed = sum(1 for _, ok, _ in results if ok)
    print(f'SUMMARY {passed}/{len(results)} passed')
    for name, ok, detail in results:
        if not ok: print('FAILED:', name, detail)
