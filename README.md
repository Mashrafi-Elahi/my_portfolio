# Mashrafi Elahi: portfolio

A Flutter Web portfolio for Mashrafi Elahi, an AI engineer and mobile
developer in Dhaka. A swarm of agent cursors builds the page as it loads, and
DoctorDesk Mobile leads the projects.

Live: https://mashrafi-elahi.github.io/my_portfolio/

LLM-assisted.

## Design

Agent cursors build the page (`lib/ui/agents.dart`). They draw the hero on load,
then carry in or write each block the first time it scrolls into view. One icon
in the header stops them all or plays them again.

The hero photo turns into binary as the page scrolls. Below 980px wide the hero has no photo. The digits come from
`lib/ui/portrait_grid.dart`, a 108 x 74 brightness map of
`assets/images/portrait/mashrafi.webp`. If the photo changes, make the map again.

Security (`/#/security`, with its own palette) and About (`/#/about`) are their
own pages.

| Token     | Light     | Dark      | Security  | Use                                  |
| --------- | --------- | --------- | --------- | ------------------------------------ |
| Ground    | `#E9EDF2` | `#0E1320` | `#071A1C` | Page background                      |
| Ink       | `#14213D` | `#E8ECF6` | `#E0F5F0` | Text                                 |
| Blueprint | `#2448C9` | `#141B2E` | `#04211F` | Hero band                            |
| Running   | `#F2B33D` | `#F2B33D` | `#F2B33D` | In-development status, focus on blue |
| Pass      | `#1E7A52` | `#5BC995` | `#6FE0C8` | Live status                          |

Type: Bricolage Grotesque (display) and Public Sans (body), bundled under `assets/fonts/` with their OFL licences.

With reduced motion on, the finished page shows at once.
`web/index.html` shows the name, summary and links until Flutter's first frame.

Theme follows the system. `?theme=light` or `?theme=dark` pins one, and the
header button switches it.

## Content

All content lives in `lib/portfolio_data.dart`:

- `projects`: `latestProjectNumber` picks the one shown big at the top. Add one `projectPreview(...)` call. Its `group`
  picks the heading it sits under. Links, image, team,
  points and note are optional and hide themselves when omitted. Never add a
  `repoUrl` for a private repository or a `liveUrl` that does not answer.
- `notes`: blog posts and academic notes on the About page. With a `url` a note
  opens where it was published. Without one, its `paragraphs` show at
  `/#/notes/<slug>`.
- `aiShelves`: the AI projects section. Each shelf says "Coming soon" until it
  has a project.
- `ctfs`, `securityGoals`, `securityLabs`: the Security page.
- `experience`, `results`, `education`, `community`, `certifications`,
  `skills`, `labProjects`: plain lists taken from the CV.

The downloadable CV is `web/cv/Mashrafi-Elahi-CV.pdf`, a copy of the CV with
the phone number removed. Replace it when the CV changes, and keep the phone
number out.

## Contact form

**Contact me** opens a form with a topic, a message and an optional reply address.
It posts to Web3Forms, which forwards it to the inbox the access key was made
for. The site never shows an email address. Without a key,
**Contact me** points to LinkedIn instead.

The GitHub Pages workflow passes the `WEB3FORMS_ACCESS_KEY` repository secret
as a `--dart-define`. Turn on domain restriction for the key in Web3Forms. For
a custom backend, build with
`--dart-define=CONTACT_FORM_ENDPOINT=https://your-domain/api/contact`.

## Staying awake

GitHub Pages does not sleep. The free MFS Super Agent backend does, so
`.github/workflows/keep-awake.yml` pings it about every 10 minutes. It runs only
from `main`, GitHub can delay it, and GitHub turns it off after 60 days without
repository activity.

## Link preview

`web/social-card.png` (1200 x 627) is what LinkedIn shows. If the hero changes,
take a new screenshot. If the URL changes, update the `og:` tags in
`web/index.html`.

## Run and verify

```bash
flutter pub get
flutter run -d chrome
flutter analyze
flutter test
flutter build web --release --base-href /my_portfolio/
```

Pushing to `main` runs the analyzer and tests, then deploys to GitHub Pages through
`.github/workflows/deploy-pages.yml`. Pull requests build but do not deploy.

## Structure

```text
lib/main.dart                   Entry point
lib/portfolio_app.dart          App shell, theme mode, header, page order
lib/portfolio_data.dart         All content and the project registry
lib/contact_form_service.dart   Contact form forwarding
lib/ui/tokens.dart              Palette, type helpers, theme
lib/ui/common.dart              Focusable buttons, links, section layout
lib/ui/hero.dart                Hero
lib/ui/agents.dart              Agent cursors, wireframes, reveals
lib/ui/binary_portrait.dart     Photo that turns into binary
lib/ui/portrait_grid.dart       Brightness map for the binary photo
lib/ui/projects.dart            Featured project, project cards, screenshots
lib/ui/sections.dart            Experience, hackathons, contact
lib/ui/sub_page.dart            Shared header for the other pages
lib/ui/about_page.dart          About page, notes and single notes
lib/ui/security_page.dart       Security page
lib/ui/brand_marks.dart         GitHub and LinkedIn icon paths
lib/ui/contact_dialog.dart      Message form
lib/platform/                   Opens links in a new tab with noopener
web/                            HTML shell, CV file, icons
```

Some images from the previous design remain in `assets/` but are not bundled.
