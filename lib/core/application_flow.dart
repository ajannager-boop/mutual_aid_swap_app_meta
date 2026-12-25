/// Pure status-transition helpers for the selection flow, shared by
/// UI and tests. Firestore rules enforce the same transitions
/// server-side; these only decide which buttons to show.
library;

const kOpenInterestStatuses = ['pending', 'chatting', 'waitlisted'];

bool canWithdraw(String status) =>
    kOpenInterestStatuses.contains(status) || status == 'active';

bool canReapply(String status) =>
    status == 'withdrawn' || status == 'rejected' || status == 'not_selected';

bool isChatWritable(String status) =>
    status == 'chatting' || status == 'active' || status == 'completed';

/// Statuses that end when a listing closes/expires without them.
bool endsOnListingClose(String status) =>
    kOpenInterestStatuses.contains(status);
