# Strova CRM — Hosted Version
## crm.strovadigital.com

---

## Step 1 — Run the Database Schema in Supabase

1. Go to supabase.com → your project
2. Click **SQL Editor** in the left sidebar
3. Click **New query**
4. Open the file `supabase-schema.sql` from this folder
5. Copy everything and paste it into the SQL editor
6. Click **Run** (green button)
7. You should see "Success. No rows returned"

---

## Step 2 — Deploy to Vercel

1. Go to vercel.com → Sign up with GitHub
2. Click **Add New → Project**
3. Click **"Import Git Repository"** — but since we have a folder, choose **"Deploy from CLI"** or drag and drop
4. Actually easiest: Go to vercel.com/new → click **"Continue with GitHub"**
5. Create a new GitHub repo called `strova-crm` (github.com/new)
6. Upload this entire folder to that repo
7. Back in Vercel, import that repo
8. Under **Environment Variables**, add:
   - `VITE_SUPABASE_URL` = `https://zyosiysuyjmbjpulzwxy.supabase.co`
   - `VITE_SUPABASE_ANON_KEY` = (your anon key)
9. Click **Deploy**

---

## Step 3 — Connect crm.strovadigital.com

1. In Vercel, go to your project → **Settings → Domains**
2. Add `crm.strovadigital.com`
3. Vercel gives you a CNAME record
4. Go to wherever strovadigital.com DNS is managed (GoDaddy, Cloudflare, Namecheap etc)
5. Add a CNAME record: `crm` → the value Vercel gives you
6. Wait 5-10 minutes → done

---

## Step 4 — Import your existing data

1. Open crm.strovadigital.com on the Mac where you've been using the local HTML file
2. Create your account and sign in
3. Click **📥 Import** in the top right
4. This pulls everything from localStorage into Supabase
5. Now open it on your MacBook — sign in — all your data is there

---

## Credentials
- Supabase URL: https://zyosiysuyjmbjpulzwxy.supabase.co
- Project: strova-crm
