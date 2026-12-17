# Quantum Academy RP

A dark-fantasy public encyclopedia with authenticated, selected-member editing.

## Current implementation
- Responsive dark fantasy homepage and archive navigation.
- Sections for characters, RPG profiles, artwork, world atlas, families, equipment, and stories.
- Search across archive entries.
- Supabase email/password sign-in.
- Editor/owner-only create, update, delete, and artwork uploads.
- Six-stat RPG chart display and editor fields.
- Public read access; editing requires an approved Supabase profile role.

## Publish the public site
In GitHub, open **Settings → Pages**. Select **Deploy from a branch**, branch `main`, folder `/(root)`, and save. The repository must remain public for free GitHub Pages hosting.

## Connect Supabase (required for in-site editing)
1. Create a free project at https://supabase.com/.
2. In Supabase **SQL Editor**, run the full contents of `supabase-schema.sql`.
3. In **Project Settings → API**, copy the Project URL and anon/public key.
4. Put those values into `config.js` as `supabaseUrl` and `supabaseAnonKey`. The anon key is intended for browser use; NEVER use the service_role key.
5. In Supabase **Authentication → Providers / Sign In**, enable Email. Disable public sign-ups.
6. Invite your own email in **Authentication → Users → Invite user**. Accept the invitation and sign in to the site once.
7. In SQL Editor, promote your account to owner:
```sql
update public.profiles set role = 'owner' where id = (select id from auth.users where email = 'YOUR_EMAIL');
```
8. Invite selected members from **Authentication → Users → Invite user**. After each member has signed in once, grant editing:
```sql
update public.profiles set role = 'editor' where id = (select id from auth.users where email = 'MEMBER_EMAIL');
```
All other accounts default to `viewer`. Keep public sign-ups disabled.

## Editing model
- Anyone can browse public archive entries and artwork.
- Only accounts with `owner` or `editor` role can create, update, delete entries or upload artwork.
- Role changes are performed by the owner in Supabase SQL Editor. The client cannot promote its own role.
- GitHub repository collaborators can also edit source code. Give Write access only to trusted maintainers.

## Important scope and next development
This is the first functional application scaffold, not the finished encyclopedia. It provides generic editable entries for each archive section, starter characters, six-stat fields, and image uploads. Dedicated visual family-tree rendering, a true interactive geographic map, richer per-character detail fields, multi-panel comic/story tools, audit history, and more advanced media management remain future enhancements.