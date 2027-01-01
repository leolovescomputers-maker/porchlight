# Porchlight

An imaginary late-90s dial-up online service: modem sounds, live chat parlors, member profiles, letters, a homepage builder and a fuse box puzzle.

- **Windows:** download `Porchlight.exe` from [Releases](https://github.com/leolovescomputers-maker/porchlight/releases/latest). It opens in its own window using Microsoft Edge.
- **Any browser:** open `index.html`.

## Accounts and chat

Sign up with just a porch name: no email or password. Your account lives on your computer, so clearing the app's data or switching computers means signing up again. Close it any time under "My account", which also deletes your parlor messages.

The parlors and member profiles are public to anyone using Porchlight. Anyone marked "(regular)" is scripted, and so are the people who answer letters. Without a connection, only the scripted characters are there.

## Building

- `windows\build.cmd` builds the .exe with the C# compiler included with Windows.
- `supabase/schema.sql` sets up the database. The key in `index.html` is Supabase's public one; the database rules decide what each person may do.
