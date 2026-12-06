# ClassFocus Day 1 API contract draft

Review with all four members before treating this draft as agreed. The assignment
and technical documentation supply the endpoint paths and rules. The JSON
fields, code format, error names, and identifier choices below are proposals.

## Shared rules

- Demo backend port is 3000. Test on the laptop with http://localhost:3000.
  Android uses the laptop address reachable from the hotspot as a configurable base URL.
- JSON request bodies use Content-Type application/json. Protected routes use
  Authorization: Bearer <token>. Roles are LECTURER and STUDENT.
- API identifiers are UUID strings. Timestamps use ISO 8601 UTC.
- QR scanners return a six-character uppercase alphanumeric join code as plain text.
  Trim and uppercase manual input. Both join methods send the same JSON.
- Errors use {"error":"ERROR_CODE"}. Use 400 for invalid input, 401 for missing
  or invalid authentication, and 403 for insufficient permissions.

## Member 2 routes

| Endpoint | Caller | Request | Success response |
|---|---|---|---|
| GET /health | Anyone | None | 200 `{"status":"ok"}` |
| POST /api/auth/login | Anyone | `{"username":"student1","password":"ClassFocusDemo1!"}` | 200 `{"token":"<jwt>","role":"STUDENT"}` |
| POST /api/sessions | Lecturer | `{"courseId":"<uuid>","title":"DSA Demo"}` | 201 `{"sessionId":"<uuid>","joinCode":"ABC123","status":"ACTIVE","startTime":"2026-12-06T09:00:00Z"}` |
| GET /api/sessions/:id/qr | Session lecturer | None | 200 `{"joinCode":"ABC123","qrPayload":"ABC123"}` |
| POST /api/sessions/join | Student | `{"joinCode":"ABC123"}` | 200 `{"sessionId":"<uuid>","status":"ACTIVE","startTime":"2026-12-06T09:00:00Z"}` |
| POST /api/sessions/:id/end | Session lecturer | None | 200 `{"sessionId":"<uuid>","status":"ENDED","endTime":"2026-12-06T09:10:00Z"}` |

Login uses 401 INVALID_CREDENTIALS for an unsuccessful login. Joining uses
404 INVALID_JOIN_CODE for an unknown code and 409 SESSION_ENDED for an
ended session. Rejoining an active session returns the same success without
creating another membership. Member 2 calls Member 4's finalization logic on
End Session. Agree on a shared transaction so a failed calculation can be
retried. After successful finalization, a repeated end request returns the
existing end result.

## Member 3 and Member 4 handoff proposals

- POST /api/events/batch uses a student token. Example body:
  `{"sessionId":"<uuid>","events":[{"eventId":"<uuid>","eventType":"SCREEN_OFF","eventTimestamp":"2026-12-06T09:02:00Z","packageName":null}]}`.
  Suggested 200 reply: `{"acknowledgedEventIds":["<uuid>"]}`. Include
  already-stored IDs in acknowledgements for valid retries of the same event.
  Derive student identity from the token and validate membership.
- POST /api/heartbeat uses a student token. Example body:
  `{"sessionId":"<uuid>","deviceTime":"2026-12-06T09:02:00Z"}`.
  Suggested 200 reply: `{"receivedAt":"2026-12-06T09:02:01Z"}`.
- GET /api/sessions/:id/overview is for the session lecturer. Suggested shape:
  `{"sessionId":"<uuid>","status":"ACTIVE","students":[{"studentId":"<uuid>","fullName":"Demo Student 1","connectionStatus":"CONNECTED"}]}`.
  Proposed connection values are CONNECTED and DISCONNECTED. Final attendance
  values are PRESENT, ABSENT and PENDING_REVIEW. Live views show connection
  status during an active session.
- GET /api/students/me/reports uses the authenticated student's identity.
  Members 1 and 4 should agree on summary, timeline, violation and
  connectivity fields. Member 4 should also confirm class report routes and
  agree on when queued events can still reach the server before finalization.

## Day 1 review

- Members 1 and 2 confirm login, join and QR examples.
- Members 3 and 4 confirm event and heartbeat examples.
- Members 2 and 4 confirm overview and end-session behavior.
- Members 1 and 4 confirm student report examples.
