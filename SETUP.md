# PHENOL website setup

## Files
- `index.html`: customer storefront and order form
- `admin.html`: private login and order dashboard
- `config.js`: public Supabase URL and anon/publishable key placeholders
- `supabase-setup.sql`: database table and access policies

## Finish the database connection
1. Create a Supabase project.
2. Open SQL Editor, paste all of `supabase-setup.sql`, and run it.
3. In Project Settings → API (or API Keys), copy the Project URL and anon/public (publishable) key. Put them into `config.js`. Never use a service_role/secret key in browser code.
4. In Authentication settings, turn off public sign-ups. Create your own admin user from the Supabase dashboard (Authentication → Users → Add user). Use a strong private password.
5. Open `admin.html` and sign in using that email/password.

## Important
The public website can accept customer order inserts, while only authenticated users can read/update orders. Keep the admin account private. The current dashboard treats signed-in Supabase users as admins, so public sign-ups must remain disabled. For production, have a trusted adult help manage the database and customer data. The site does not process payments.
