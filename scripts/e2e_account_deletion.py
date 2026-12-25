#!/usr/bin/env python3
"""Full-fixture account-deletion test.

Phase setup: create temp accounts A (to be deleted in the app UI) and
B (counterparty) and build every kind of data A can own: profile,
private contact, block, notification, own listing + photo, own group
with B inside, applications both ways with messages, a completed
application with mutual ratings, and A as participant in B's group
with a group message. State (incl. A's password) goes to
/tmp/deltest-state.json, never into the repo.

Then sign in as A in the app and delete the account from
Profile > Settings. Phase verify: as B, assert everything of A's is
gone (rating ABOUT A remains, B's own group/message remains) and A
can no longer sign in. Phase cleanup removes B's fixtures/account.
"""
import json, re, secrets, string, sys, time, urllib.request, urllib.error
from datetime import datetime, timedelta, timezone
from pathlib import Path

src = Path(__file__).resolve().parent.parent.joinpath('lib/core/firebase_options.dart').read_text()
API_KEY = re.findall(r"apiKey: '([^']+)'", src)[1]
PROJECT = 'paylas-yardimlasma'
FS = f'https://firestore.googleapis.com/v1/projects/{PROJECT}/databases/(default)/documents'
REF = {'Referer': 'https://paylas-yardimlasma.web.app/', 'Content-Type': 'application/json'}
STATE = Path('/tmp/deltest-state.json')
users = {}
results = []

def check(name, cond, detail=''):
    results.append(bool(cond))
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

def set_doc(actor, path, fields):
    st, _ = http('PATCH', f'{FS}/{path}',
                 {'fields': {k: enc(v) for k, v in fields.items()}},
                 users[actor]['token'])
    return st

def update_doc(actor, path, fields):
    mask = '&'.join(f'updateMask.fieldPaths={k}' for k in fields)
    st, _ = http('PATCH', f'{FS}/{path}?{mask}',
                 {'fields': {k: enc(v) for k, v in fields.items()}},
                 users[actor]['token'])
    return st

def get_doc(actor, path):
    return http('GET', f'{FS}/{path}', token=users[actor]['token'])

def delete_doc(actor, path):
    st, _ = http('DELETE', f'{FS}/{path}', token=users[actor]['token'])
    return st

def notify(actor, recipient_uid, nid, fields):
    body = {'writes': [{
        'update': {'name': f'projects/{PROJECT}/databases/(default)/documents/users/{recipient_uid}/notifications/{nid}',
                   'fields': {k: enc(v) for k, v in fields.items()}},
        'updateTransforms': [{'fieldPath': 'createdAt', 'setToServerValue': 'REQUEST_TIME'}],
    }]}
    st, _ = http('POST', f'{FS}:commit', body, users[actor]['token'])
    return st

def now_iso(days=0):
    return (datetime.now(timezone.utc) + timedelta(days=days)).strftime('%Y-%m-%dT%H:%M:%S.000Z')

def sign_up(email, pw):
    st, r = http('POST', f'https://identitytoolkit.googleapis.com/v1/accounts:signUp?key={API_KEY}',
                 {'email': email, 'password': pw, 'returnSecureToken': True})
    assert st == 200, (st, r.get('error', {}).get('message'))
    return {'uid': r['localId'], 'token': r['idToken'], 'email': email}

def sign_in(email, pw):
    return http('POST', f'https://identitytoolkit.googleapis.com/v1/accounts:signInWithPassword?key={API_KEY}',
                {'email': email, 'password': pw, 'returnSecureToken': True})

def listing(owner, name, title, capacity=1, participants=None, kind='request'):
    return {
        'ownerId': owner, 'ownerName': name, 'ownerVerified': False,
        'title': title, 'description': 'deletion fixture', 'offerCategory': 'other',
        'subcategory': '', 'kind': kind, 'status': 'open',
        'locationLabel': 'Eindhoven', 'countryCode': 'NL', 'city': 'Eindhoven',
        'latitude': 51.44, 'longitude': 5.48, 'rewardNote': '',
        'createdAt': now_iso(), 'expiresAt': now_iso(14), 'capacity': capacity,
        'eventAt': now_iso(2) if capacity > 1 else None,
        'participants': participants or [owner], 'hasPhoto': False}

def setup():
    ts = int(time.time())
    pw = ''.join(secrets.choice(string.ascii_letters + string.digits) for _ in range(20)) + 'Aa1'
    users['A'] = sign_up(f'deltest-{ts}-a@example.com', pw)
    users['B'] = sign_up(f'deltest-{ts}-b@example.com', pw)
    A, B = users['A']['uid'], users['B']['uid']
    ids = {'ts': ts, 'pw': pw, 'A': A, 'B': B,
           'emailA': users['A']['email'], 'emailB': users['B']['email']}
    for key, name in [('A', 'Del Owner'), ('B', 'Del Helper')]:
        u = users[key]
        st = set_doc(key, f"users/{u['uid']}", {
            'name': name, 'photoUrl': '', 'skills': ['math'], 'bio': 'fixture',
            'languages': ['en'], 'city': 'Eindhoven', 'countryCode': 'NL',
            'latitude': 51.44, 'longitude': 5.48, 'emailVerified': False,
            'rating': 0, 'helpGiven': 0, 'helpReceived': 0, 'createdAt': now_iso()})
        check(f'{key} profile', st == 200, f'http {st}')
    check('A private contact', set_doc('A', f'users/{A}/private/contact',
          {'email': users['A']['email']}) == 200)
    check('A blocks someone', set_doc('A', f'users/{A}/blocks/someone-else',
          {'createdAt': now_iso()}) == 200)

    # A own listing + photo; B applies, accepted, messages both ways.
    ids['reqA'] = f'del{ts}reqA'
    check('A listing', set_doc('A', f"requests/{ids['reqA']}",
          listing(A, 'Del Owner', 'A listing')) == 200)
    check('A listing photo', set_doc('A', f"listingPhotos/{ids['reqA']}",
          {'ownerId': A, 'data': 'aGVsbG8='}) == 200)
    update_doc('A', f"requests/{ids['reqA']}", {'hasPhoto': True})
    ids['appBA'] = f"{ids['reqA']}_{B}"
    set_doc('B', f"applications/{ids['appBA']}", {
        'requestId': ids['reqA'], 'ownerId': A, 'applicantId': B,
        'status': 'pending', 'rsvp': '', 'createdAt': now_iso()})
    update_doc('A', f"applications/{ids['appBA']}", {'status': 'active'})
    update_doc('A', f"requests/{ids['reqA']}", {'participants': [A, B]})
    for actor, mid, text in [('A', 'm1', 'from A'), ('B', 'm2', 'from B')]:
        st = set_doc(actor, f"applications/{ids['appBA']}/messages/{mid}", {
            'applicationId': ids['appBA'],
            'senderId': users[actor]['uid'], 'text': text, 'createdAt': now_iso()})
        check(f'{actor} chat message', st == 200, f'http {st}')
    check('B notification to A', notify('B', A, f'del{ts}n1', {
        'type': 'message_received', 'actorId': B, 'actorName': 'Del Helper',
        'listingId': ids['reqA'], 'listingTitle': 'A listing',
        'applicationId': ids['appBA'], 'stars': 0, 'read': False}) == 200)

    # B listing; A applies, completed, mutual ratings.
    ids['reqB'] = f'del{ts}reqB'
    set_doc('B', f"requests/{ids['reqB']}", listing(B, 'Del Helper', 'B listing'))
    ids['appAB'] = f"{ids['reqB']}_{A}"
    set_doc('A', f"applications/{ids['appAB']}", {
        'requestId': ids['reqB'], 'ownerId': B, 'applicantId': A,
        'status': 'pending', 'rsvp': '', 'createdAt': now_iso()})
    update_doc('B', f"applications/{ids['appAB']}", {'status': 'active'})
    update_doc('B', f"requests/{ids['reqB']}", {'participants': [B, A]})
    set_doc('A', f"applications/{ids['appAB']}/messages/m1",
            {'applicationId': ids['appAB'], 'senderId': A,
             'text': 'A here', 'createdAt': now_iso()})
    update_doc('B', f"applications/{ids['appAB']}", {'status': 'completed'})
    ids['ratingAB'] = f"{ids['appAB']}_{A}"
    ids['ratingBA'] = f"{ids['appAB']}_{B}"
    check('A rates B', set_doc('A', f"ratings/{ids['ratingAB']}", {
        'applicationId': ids['appAB'], 'fromUid': A, 'toUid': B,
        'stars': 5, 'comment': 'great', 'createdAt': now_iso()}) == 200)
    check('B rates A', set_doc('B', f"ratings/{ids['ratingBA']}", {
        'applicationId': ids['appAB'], 'fromUid': B, 'toUid': A,
        'stars': 4, 'comment': 'good', 'createdAt': now_iso()}) == 200)

    # A own group with B participant + group messages both.
    ids['grpA'] = f'del{ts}grpA'
    set_doc('A', f"requests/{ids['grpA']}",
            listing(A, 'Del Owner', 'A group', capacity=4, kind='offer'))
    ids['appGrpBA'] = f"{ids['grpA']}_{B}"
    set_doc('B', f"applications/{ids['appGrpBA']}", {
        'requestId': ids['grpA'], 'ownerId': A, 'applicantId': B,
        'status': 'pending', 'rsvp': '', 'createdAt': now_iso()})
    update_doc('A', f"applications/{ids['appGrpBA']}", {'status': 'active'})
    update_doc('A', f"requests/{ids['grpA']}", {'participants': [A, B]})
    for actor, mid in [('A', 'g1'), ('B', 'g2')]:
        st = set_doc(actor, f"requests/{ids['grpA']}/groupMessages/{mid}", {
            'senderId': users[actor]['uid'],
            'senderName': 'Del Owner' if actor == 'A' else 'Del Helper',
            'text': f'group from {actor}', 'createdAt': now_iso()})
        check(f'{actor} group message in A group', st == 200, f'http {st}')

    # B group with A participant + A group message (must be erased),
    # B group message (must remain).
    ids['grpB'] = f'del{ts}grpB'
    set_doc('B', f"requests/{ids['grpB']}",
            listing(B, 'Del Helper', 'B group', capacity=4, kind='offer'))
    ids['appGrpAB'] = f"{ids['grpB']}_{A}"
    set_doc('A', f"applications/{ids['appGrpAB']}", {
        'requestId': ids['grpB'], 'ownerId': B, 'applicantId': A,
        'status': 'pending', 'rsvp': '', 'createdAt': now_iso()})
    update_doc('B', f"applications/{ids['appGrpAB']}", {'status': 'active'})
    update_doc('B', f"requests/{ids['grpB']}", {'participants': [B, A]})
    for actor, mid in [('A', 'g1'), ('B', 'g2')]:
        st = set_doc(actor, f"requests/{ids['grpB']}/groupMessages/{mid}", {
            'senderId': users[actor]['uid'],
            'senderName': 'Del Owner' if actor == 'A' else 'Del Helper',
            'text': f'group from {actor}', 'createdAt': now_iso()})
        check(f'{actor} group message in B group', st == 200, f'http {st}')

    STATE.write_text(json.dumps(ids))
    print(f"STATE saved; A email for UI sign-in: {ids['emailA']}")
    print(f"SUMMARY setup {sum(results)}/{len(results)}")

def load_b():
    ids = json.loads(STATE.read_text())
    st, r = sign_in(ids['emailB'], ids['pw'])
    assert st == 200, 'B sign-in failed'
    users['B'] = {'uid': ids['B'], 'token': r['idToken'], 'email': ids['emailB']}
    return ids

def verify():
    ids = load_b()
    A = ids['A']
    gone = [
        ('A public profile', f"users/{A}"),
        ('A own listing', f"requests/{ids['reqA']}"),
        ('A listing photo', f"listingPhotos/{ids['reqA']}"),
        ('A own group', f"requests/{ids['grpA']}"),
        ('application B->A', f"applications/{ids['appBA']}"),
        ('application A->B', f"applications/{ids['appAB']}"),
        ('application B->A group', f"applications/{ids['appGrpBA']}"),
        ('application A->B group', f"applications/{ids['appGrpAB']}"),
        ('rating given by A', f"ratings/{ids['ratingAB']}"),
        ('A group message in B group', f"requests/{ids['grpB']}/groupMessages/g1"),
    ]
    for name, path in gone:
        st, _ = get_doc('B', path)
        check(f'{name} gone', st in (403, 404), f'http {st}')
    stays = [
        ('rating about A remains', f"ratings/{ids['ratingBA']}"),
        ('B listing remains', f"requests/{ids['reqB']}"),
        ('B group remains', f"requests/{ids['grpB']}"),
        ('B group message remains', f"requests/{ids['grpB']}/groupMessages/g2"),
        ('B profile remains', f"users/{ids['B']}"),
    ]
    for name, path in stays:
        st, _ = get_doc('B', path)
        check(name, st == 200, f'http {st}')
    # A private subcollections: B must not read them (gone or denied).
    for name, path in [('A private contact', f'users/{A}/private/contact'),
                       ('A block', f'users/{A}/blocks/someone-else'),
                       ('A notification', f"users/{A}/notifications/del{ids['ts']}n1")]:
        st, _ = get_doc('B', path)
        check(f'{name} unreadable', st in (403, 404), f'http {st}')
    st, _ = sign_in(ids['emailA'], ids['pw'])
    check('A can no longer sign in', st != 200, f'http {st}')
    print(f"SUMMARY verify {sum(results)}/{len(results)}")

def cleanup():
    ids = load_b()
    B = ids['B']
    for path in [f"ratings/{ids['ratingBA']}",
                 f"requests/{ids['grpB']}/groupMessages/g2",
                 f"requests/{ids['grpB']}", f"requests/{ids['reqB']}",
                 f'users/{B}']:
        print(path, delete_doc('B', path))
    st, _ = http('POST', f'https://identitytoolkit.googleapis.com/v1/accounts:delete?key={API_KEY}',
                 {'idToken': users['B']['token']})
    print('B auth delete', st)
    STATE.unlink(missing_ok=True)

if __name__ == '__main__':
    {'setup': setup, 'verify': verify, 'cleanup': cleanup}[sys.argv[1]]()
