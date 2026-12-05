# Vitals — setup

Three parts. Part 1 gets the app on your phone (~5 min). Part 2 turns on sync between phone and laptop (~10 min). Part 3 pulls in your Apple Health history.

Part 1 works on its own. If you only ever do Part 1, you have a fully working app — just with data living on one device.

**Files to upload:** `index.html`, `manifest.webmanifest`, `sw.js`, `icon-192.png`, `icon-512.png`, `icon-maskable-512.png`, `apple-touch-icon.png`. All seven, all in the same folder, no subfolders.

---

## Part 1 — Put it on your phone

All of this is done in a browser. No git, no terminal.

1. Go to **github.com** and sign in (create a free account if you don't have one).
2. Click the **+** in the top-right → **New repository**.
3. Name it `vitals`. Set it to **Public**. *(Pages needs Public on the free plan. Your health data is never in these files — it lives in your browser and, if you set up Part 2, your own private database.)*
4. Click **Create repository**.
5. On the next screen click **uploading an existing file**.
6. Drag in all seven files listed above. Wait for them to finish, then click **Commit changes**.
7. Go to the **Settings** tab of the repo → **Pages** in the left sidebar.
8. Under *Build and deployment* → *Source*, choose **Deploy from a branch**. Set branch to **main** and folder to **/ (root)**. Click **Save**.
9. Wait 1–2 minutes, then refresh that page. You'll see: *Your site is live at `https://YOURNAME.github.io/vitals/`*.

**Install it on the iPhone:**

10. Open that URL in **Safari** (must be Safari — Chrome on iOS can't install web apps).
11. Tap the **Share** button (square with an arrow) → scroll down → **Add to Home Screen** → **Add**.
12. Launch it from the home screen icon. Full screen, no browser bar, works offline.

> **Updating later:** re-upload the changed file to the repo, then bump `CACHE = 'vitals-v1'` to `'vitals-v2'` in `sw.js` and upload that too. Without the bump, phones keep serving the cached old version.

---

## Part 2 — Sync between phone and laptop

This uses Supabase's free tier. You create the project and sign in yourself — the app only ever stores the connection details you paste in.

### 2a. Create the database

1. Go to **supabase.com** → **Start your project** → sign in with GitHub.
2. **New project.** Name it `vitals`. Choose a region near you. It will ask you to set a database password — save it in your password manager; you won't need it for the app.
3. Wait ~2 minutes for it to finish provisioning.
4. In the left sidebar click **SQL Editor** → **New query**.
5. Open `supabase-setup.sql` (included alongside this guide), copy the whole thing, paste it in, click **Run**. You should see *Success. No rows returned.*

### 2b. Point the app at it

6. Left sidebar → **Project Settings** (gear) → **API**.
7. Copy the **Project URL** (looks like `https://abcdefgh.supabase.co`).
8. Copy the **anon public** key (a long string starting `eyJ…`). This one is safe to paste into the app — it's public by design, and the security policy you just ran is what actually protects your data.
9. In Vitals, go to **Settings → Sync across devices**, paste both values, hit **Save connection**.

### 2c. Sign in

10. Still in Settings, enter your email → **Email me a sign-in link**.
11. Check your inbox and open the link **on that same device**. You'll land back in Vitals, signed in.
12. Repeat steps 10–11 on your other device. Same email, and both devices now share one dataset.

The dot at the top-right shows sync state: grey = off, amber = syncing, green = synced, red = error. It syncs on launch, when you switch back to the app, and a few seconds after any edit.

**How conflicts resolve:** each day is timestamped independently, and the most recently edited version of that day wins. So editing Monday on your laptop and Tuesday on your phone is completely safe. Editing *the same day* on both while offline means the later edit wins.

> **On the free tier**, Supabase pauses projects after ~1 week of no activity. If sync starts failing after a break, open your Supabase dashboard and click **Restore project**.

---

## Part 3 — Import Apple Health

1. On your iPhone open **Health** → tap your **profile picture** (top right).
2. Scroll to the bottom → **Export All Health Data** → **Export**. This takes a few minutes and produces `export.zip`.
3. Get it onto your computer (AirDrop, or save to Files → iCloud Drive).
4. **Unzip it.** Inside the `apple_health_export` folder is **`export.xml`** — that's the file you need.
5. Open Vitals **on your laptop** → **Import** → drop `export.xml` in.

It reads steps, active energy, exercise minutes, distance, resting heart rate, HRV, sleep stages, mindful sessions, and full macros — and drops your logged workouts straight onto the daily timeline. Exports of several hundred MB are fine; it's parsed in chunks so the tab stays responsive. Nothing is uploaded — parsing happens entirely in your browser.

Do this on the laptop rather than the phone: the file is large, and if sync is on, the results reach your phone by themselves.

---

## Everyday use

- **Date picker** — tap the date at the top right and a calendar drops down. Days with data are tinted by their score, so you can see at a glance where the gaps are. Arrows still step one day at a time.
- **Dashboard** — score, five pillars, and one-tap habit toggles.
- **Timeline** — tap empty space to place a block, tap a block to edit.
- **Habits** — Today / Weekly / Yearly. Yearly defaults to a 6-month window; widen it with 3M / 6M / 1Y.
- **Habit deep-dive** — tap any activity's name, or any square in its year map, to open its own page: days followed, adherence rate, best streak, a month calendar you can tap to toggle individual days, weekday breakdown, month-by-month history, every streak you've had, and how your score/mood/sleep differ on days you kept it versus days you didn't.
- **Month** — calendar plus a day-by-day grid of every activity.
- **Statistics** — descriptive stats for every metric, correlation matrix, day-of-week breakdown, month-over-month.
- **Settings** — edit your non-negotiables, adjust goals, take backups.

**Take a backup occasionally.** Settings → *Export backup (.json)*. If you use sync, your data is already in your own database, but a local file costs nothing.

---

## If something goes wrong

**Icon is generic / it opens in a browser bar.** The manifest or icons didn't upload, or aren't in the same folder as `index.html`. Check all seven files are at the repo root.

**"Read failed (401)" or "(404)" on sync.** 401 = the SQL from Part 2a didn't run, or you pasted the wrong key (must be *anon public*, not *service_role*). 404 = the table doesn't exist; re-run the SQL.

**Magic link doesn't sign me in.** Open the link on the device you want signed in, not a different one. If it still fails, in Supabase go to **Authentication → URL Configuration** and add your Pages URL to *Redirect URLs*.

**Changes to the app don't show up on my phone.** That's the service worker serving its cache. Bump the `CACHE` version in `sw.js` and re-upload.

**Data disappeared.** If you were opening the file directly from Files rather than from your Pages URL, iOS treats it as untrusted storage and can clear it. Always launch from the home screen icon.

---

## Hosting on Vercel with accounts (login / logout)

1. Import the GitHub repo into Vercel (framework: Other, no build command). Every push redeploys.
2. In Supabase run `supabase-setup.sql` once (same as Part 2a).
3. Put your Supabase **Project URL** and **anon key** in `config.js` and push. With both filled in, Vercel serves a sign-in screen and every person's data is tied to their own account.
4. In Supabase → Authentication → URL Configuration, set **Site URL** to your Vercel address and add it under **Redirect URLs** (needed for the "email me a link" option).
5. For instant sign-up without a confirmation email, turn off *Confirm email* under Authentication → Providers → Email.

Signing out removes that account's data from the device; signing back in restores it from the cloud. Leave `config.js` empty to run without accounts.
