# YJP Diwali Mixer · RSVP

A small RSVP app for a fictional event: **YJP Diwali Mixer, Chicago, November 6**.

- **RSVP form** (`index.html`): name, email, dietary needs (Jain, vegetarian or vegan).
- **Organizer view** (`organizer.html`): behind an email + password sign-in. Shows the list, counts by dietary need, and a **CSV download**.

Live: https://sejain-lgtm.github.io/diwali-mixer-rsvp/

## How it works

```
Browser (static HTML/JS on GitHub Pages)
   │  publishable key (safe to ship)
   ▼
Supabase: Postgres + Row Level Security + Auth  (free tier)
```

There is no server to run or patch. All the security lives in the database (`schema.sql`):

| Who | Can do |
| --- | --- |
| Anyone (publishable key) | `INSERT` an RSVP (name, email, dietary only). Cannot read anything. |
| Signed-in organizer (listed in `organizers`) | `SELECT` the RSVP list. |
| Anyone else | Nothing. Public sign-up is turned off; organizers are invited by an admin. |

Other details:

- The database validates every row: name length, email format, dietary must be one of the three options. The form checks too, but the database is what you can trust.
- One RSVP per email (case-insensitive unique index). A repeat RSVP gets a friendly "already on the list" message.
- A hidden honeypot field drops simple bots.
- The organizer table uses `textContent`, never `innerHTML`, so a name like `<script>` is shown as text.
- CSV cells are quoted, and values starting with `=`, `+`, `-` or `@` are prefixed with `'` so a malicious name can't run as a formula when an organizer opens the file in Excel or Sheets.

## Run it yourself

1. Create a free Supabase project and run `schema.sql` in the SQL editor.
2. In Auth settings, turn off "Allow new users to sign up".
3. Create an organizer user (Auth → Users → Add user), then
   `insert into organizers (user_id) values ('<that user id>');`
4. Put your project URL and publishable key in `config.js`.
5. Serve the folder (any static host; here, GitHub Pages from `main`).

## What I'd add for a real YJP event

- Sign in with the existing YJP Account instead of a separate organizer password.
- One `events` table so every city reuses the same form, with organizers scoped to their own city's events.
- Confirmation and reminder emails, a capacity limit with a waitlist, and QR check-in at the door.
