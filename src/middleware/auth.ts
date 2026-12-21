import { NextFunction, Request, Response } from 'express';
import { AuthTokenPayload, verifyAuthToken } from '../utils/jwt';

declare global {
  // eslint-disable-next-line @typescript-eslint/no-namespace
  namespace Express {
    interface Request {
      auth?: AuthTokenPayload;
    }
  }
}

/**
 * Decodes a bearer token if present and attaches it as `req.auth`.
 * Never rejects a request for having no token — the existing web
 * frontend sends none at all, and this must stay backward-compatible
 * with it. Routes that want to enforce ownership should check
 * `req.auth` themselves (see `rejectMismatchedUid`), treating its
 * absence as "caller is an unauthenticated legacy client".
 */
export function attachAuthIfPresent(req: Request, _res: Response, next: NextFunction): void {
  const header = req.headers.authorization;
  if (header?.startsWith('Bearer ')) {
    const token = header.slice('Bearer '.length);
    const payload = verifyAuthToken(token);
    if (payload) req.auth = payload;
  }
  next();
}

/**
 * Soft ownership check: if the request carries a *valid* token, its uid
 * must match `uid`. If there's no token at all, the request is let
 * through unchanged (legacy web client behavior) — this only closes the
 * gap for clients that do authenticate, without breaking ones that don't
 * yet. See docs/backend_api_map.md §1 for why this isn't a hard
 * requireAuth: no route has ever required a token, and enforcing one now
 * would break the live website, which isn't in this repo to update.
 */
export function rejectMismatchedUid(req: Request, res: Response, uid: string | undefined): boolean {
  if (req.auth && uid && req.auth.uid !== uid) {
    res.status(403).json({ success: false, message: 'Not authorized for this account' });
    return true;
  }
  return false;
}
