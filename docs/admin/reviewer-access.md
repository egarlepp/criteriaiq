# Reviewer access from a website

> Contract for a website that keeps a list of reviewers and lets each of them open the CriteriaIQ demo.

A signed-in reviewer opens the **Demo Admin** from the website, with no password or authenticator code. The website is the only place access is given or removed.

It is hidden by default, because few installs have a website that signs passes. Set `DEMO_REVIEWER_ACCESS=on` in the server's environment and restart to offer it. Without it the card isn't shown, its settings can't be saved and every pass is refused.

## How it works

1. The reviewer clicks Open on the website. The website's **server** signs a pass and sends the browser to `https://<your CriteriaIQ>/#demo-pass=<pass>`. The pass is in the URL fragment, which browsers never send to a server.
2. The sign-in page removes the pass from the address and posts it to `POST /api/auth/demo-visit` as `{ "kind": "pass", "value": "<pass>" }`.
3. CriteriaIQ checks the signature with the website's public key and opens the Demo Admin under that person's name.

The website never calls CriteriaIQ, and CriteriaIQ never calls the website.

## The pass

A compact JWT signed with Ed25519, header `{"alg":"EdDSA","typ":"JWT"}`:

| Claim | Meaning |
| ----- | ------- |
| `aud` | `criteriaiq`. A pass for another app is refused |
| `sub` | The reviewer's id on the website, up to 100 characters. Keep it stable: it is how a person is recognized next time |
| `name` | Shown on the Demo Mode page and in Login History |
| `iat`, `exp` | Seconds. `exp` may be at most 120 seconds after `iat`; 60 is enough. Clocks may differ by 30 seconds |
| `jti` | Random, 16 to 100 characters. Each pass works once |
| `access_ends` | Seconds. When the person's access ends; the session never outlives it |

Don't put an email address in the pass; CriteriaIQ has no use for it.

## Setting it up

1. Make a key pair: `openssl genpkey -algorithm ed25519 -out reviewer-private.pem && openssl pkey -in reviewer-private.pem -pubout`
2. Keep the private key in the website's server-side secret store. It never belongs in a repository or in CriteriaIQ, which refuses it if pasted.
3. Set `DEMO_REVIEWER_ACCESS=on` in CriteriaIQ's environment and restart it.
4. On **Admin › Demo › Demo Mode**, create the Demo Admin login, paste the public key into **Reviewers from your website** and turn it on.

## Limits

- A session ends after 8 hours, or at `access_ends` if that is sooner. Removing someone on the website stops them coming back; a session already open runs to that limit unless an Admin uses **Sign out** on the Demo Mode page.
- Turning the switch off, or changing the key, signs out everyone who came in with a pass. So does turning app-wide demo mode off, which turns this off too, and restarting without `DEMO_REVIEWER_ACCESS=on`.
- Someone already signed in to CriteriaIQ in that browser stays signed in as they were.

See [`demo-mode.md`](demo-mode.md) "Personal access" for the rest of the rules.
