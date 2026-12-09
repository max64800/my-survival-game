## Dec 9: Chain Warden 3D page stuck at "33.9 of 33.9 MB" (F1305)

**What happened:** the owner opened the Chain Warden page and it froze at 100% loaded, with no Warden showing.

**Mistake (Claude's):** I tested the page on my own computer, where no safety rules apply, and not on the real
claude.ai site. The site only lets a page read its own files. It blocks reading "data:" text and in-memory "blob:"
data. My models had their data packed inside them as data: text, so every model failed after downloading.

**Fix:** each model is now shipped as one plain text file (the whole .glb written as base64). The page turns it back into a
model itself, and the pictures load as ordinary images, which the site allows. Tested first on a local server copying
the site's rules, then on the real published page: the Warden shows with no errors.

**Lesson:** always check a 3D page on the real published link (or a local server with the same security rules)
before saying it works.
