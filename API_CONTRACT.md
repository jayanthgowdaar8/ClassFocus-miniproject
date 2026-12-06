# ClassFocus API Contract

## Join a session

Method and path: POST /api/sessions/join
Who can call it: A logged-in student
Header: Authorization: Bearer <token>

Request body:
{"joinCode":"CLASS123"}

Success (200):
{"sessionId":"sess_001"}

Unknown code (404):
{"error":"INVALID_JOIN_CODE"}

Session already ended (409):
{"error":"SESSION_ENDED"}

QR format: The QR contains only the text ABC123.
Scanning the QR and typing the code both send the same request.
