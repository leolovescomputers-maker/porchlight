# Porchlight

An imaginary late-90s dial-up online service: modem sounds, live chat parlors, member profiles, letters, a homepage builder and a fuse box puzzle. Inspired by AOL 4.0

- **Windows:** download `Porchlight.exe` from [Releases](https://github.com/leolovescomputers-maker/porchlight/releases/latest). It opens in its own window using Microsoft Edge.
- **Any browser:** open `index.html`.

## Accounts and chat

Sign up with just a porch name: no email or password. Your account lives on your computer, so clearing the app's data or switching computers means signing up again. Close it any time under "My account", which also deletes your parlor messages.

The parlors and member profiles are public to anyone using Porchlight. Anyone marked "(regular)" is scripted, and so are the people who answer letters. Without a connection, only the scripted characters are there.

## Blocking and reporting

Click someone's name in a parlor or in Neighbors. Blocking hides them on your computer only, and they are not told. Reports go to a private table that only the project's owner can read.

## Building

- `windows\build.cmd` builds the .exe with the C# compiler included with Windows.
- `supabase/schema.sql` sets up the database. The key in `index.html` is Supabase's public one; the database rules decide what each person may do.
