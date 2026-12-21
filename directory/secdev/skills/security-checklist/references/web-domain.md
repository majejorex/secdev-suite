# Public website, domain and regulatory scope (P2-09, P2-10)

Sources checked 2026-12-21. The text is our own; IDs and article numbers come from the documents named.

## P2-09: public website and domain

Read live values only with passive public reads of the domain the user names (no `-L` to other hosts): `curl -sI https://<domain>` and `nslookup -type=TXT <domain>`, `-type=MX`, `-type=CAA`, `-type=TXT _dmarc.<domain>` (or `dig`). No scanners, no load, no logins. If the agent cannot run them, the row is UNVERIFIED with the commands to run.

| Check | MET when | Source |
|-------|----------|--------|
| Certificate | Valid, renewed automatically (managed by the CDN or ACME); http and the bare domain redirect to https | ASVS V12 |
| Headers | `Content-Security-Policy` (or at least `frame-ancestors`), `Strict-Transport-Security`, `X-Content-Type-Options: nosniff`, `Referrer-Policy`, `Permissions-Policy`. Compare the code (`_headers`, `firebase.json`, `vercel.json`, `next.config`) with the live response | ASVS V3.4, V13.4 |
| `X-XSS-Protection` | Absent or `0`. Browsers ignore it; old filters it enabled caused leaks. A finding to remove, not a P0 | Outside ASVS |
| CAA | A `CAA` record naming the CA in use. Missing: P2 NOT MET, low risk | RFC 8659 |
| Mail sender | Sends mail: SPF (`v=spf1 ... -all` or `~all`), DKIM selectors from the mail provider, DMARC `p=quarantine` or `p=reject` with `rua`. `p=none` is monitoring only | RFC 7208, RFC 6376, RFC 9989 (replaces RFC 7489) |
| Domain that sends no mail | `v=spf1 -all`, null MX (`MX 0 .`), DMARC `v=DMARC1; p=reject`. Without them anyone can send mail "from" the domain | RFC 7208, RFC 7505, RFC 9989 |

## P2-10: regulatory scope

Ask once if unknown: country, company size (staff and turnover), sector, whether it takes payments, whether customers are public bodies or companies that demand certifications. Then one line per regulation: applies or N/A, and why. Content checks below are evidence from the repo (pages, config); whether the legal text is correct is UNVERIFIED until a lawyer confirms.

| Regulation | Applies when | What to look for |
|------------|--------------|------------------|
| GDPR | Personal data of people in the EU (forms, accounts, messages, analytics) | Privacy notice: controller and contact, purposes and legal basis, retention, rights and how to use them, supervisory authority, processors (hosting, mail, messaging). Also P2-03 |
| ePrivacy cookies | Non-essential cookies or third-party embeds (maps, video, analytics) | Nothing loads before consent; refusing is as easy as accepting; the choice can be changed later |
| Spain LSSI (Ley 34/2002) art. 10 | Business website of a provider established in Spain | Legal notice with name, tax ID (NIF/CIF), address, an email address, registry data, and licences or professional body if regulated. A missing email is NOT MET |
| PCI DSS v4.0.1 | The site takes card payments | Card data never touches own servers; a hosted payment page or redirect (Stripe Checkout, Redsys redirect) keeps the scope small. Self-assessment with the provider: UNVERIFIED. No payments: N/A |
| ENS (Real Decreto 311/2022) | Systems of the Spanish public sector or its providers | Certification at the required category. Otherwise N/A |
| ISO 27001/27701, SOC 2 | Contracts or customers require them | Voluntary certifications. Without such a requirement: N/A |
| Accessibility: EAA, Directive (EU) 2019/882 (Spain: Ley 11/2023) | Services in its scope (e-commerce, banking, transport, e-books, communications) | Microenterprises providing services are exempt (art. 4(5)). Public sector sites follow other rules. Even when exempt, note basic contrast and text size; a full audit is out of scope |
