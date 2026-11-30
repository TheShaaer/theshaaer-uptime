# theshaaer-uptime

Independent probe for https://theshaaer.com/, run by GitHub Actions every 5 minutes.
It shares no infrastructure with the site (Vercel, the Hostinger VPS) or the owner's computer.

- Checks: HTTP 200 within 8 s, expected text present, TLS certificate valid with at least 14 days left.
- On a problem it opens one issue labeled `down` (GitHub emails the repository owner) and comments on it while
  the problem lasts; when the site recovers it comments and closes the issue.
- The run also fails, so GitHub's own failed-workflow email applies.
- A weekly empty commit keeps GitHub from disabling the schedule after 60 idle days.
- Rehearse a failure: Actions -> uptime -> Run workflow with `target_url` set to a URL that fails.

Public repository: it contains no secrets. Part of the migration plan in TheShaaer/theshaaer-portfolio-v2#129.
