# Mashrafi Elahi: portfolio

A Flutter Web portfolio for Mashrafi Elahi, a CSE undergraduate at BUP who
builds and ships full-stack, Flutter and AI-agent products and plays CTFs.

Live: https://mashrafi-elahi.github.io/my_portfolio/

LLM-assisted.

## Design

The page is built around one idea: an agentic build run. The hero is a
blueprint-blue band with a five-stage run (plan, build, test, ship, defend)
that plays once when it comes into view. Every project then shows a small strip
marking which of those stages Mashrafi owned on it.

| Token          | Light     | Dark      | Use                                  |
| -------------- | --------- | --------- | ------------------------------------ |
| Ground         | `#E9EDF2` | `#101826` | Page background                      |
| Ink            | `#14213D` | `#E6ECF5` | Text                                 |
| Blueprint      | `#2448C9` | `#1B348F` | Hero band, links, owned stages       |
| Running        | `#F2B33D` | `#F2B33D` | A stage in progress, focus on blue   |
| Pass           | `#1E7A52` | `#5BC995` | Live status                          |

Type: Bricolage Grotesque (display, condensed width axis) and Public Sans
(body), both bundled under `assets/fonts/` with their OFL licences. No font
CDN is used.

Motion is limited to the build run and hover feedback. With reduced motion
turned on, the run shows its finished state on the first frame.

Theme follows the system. `?theme=light` or `?theme=dark` pins one, and the
header button switches it.

## Content

All content lives in `lib/portfolio_data.dart`:

- `projects`: add one `projectPreview(...)` call. Links, image, team, stages,
  points and note are optional and hide themselves when omitted. Never add a
  `repoUrl` for a private repository or a `liveUrl` that does not answer.
- `experience`, `results`, `education`, `community`, `certifications`,
  `skills`, `labProjects`: plain lists taken from the CV.

The downloadable CV is `web/cv/Mashrafi-Elahi-CV.pdf`, a copy of the CV with
the phone number removed. Replace it when the CV changes, and keep the phone
number out.

## Private contact form

**Send a message** posts to Web3Forms, which forwards to the inbox registered
to its access key. The page never shows the recipient address; the visitor's
email becomes the reply address.

The GitHub Pages workflow passes the `WEB3FORMS_ACCESS_KEY` repository secret
as a `--dart-define`. Turn on domain restriction for the key in Web3Forms. For
a custom backend, build with
`--dart-define=CONTACT_FORM_ENDPOINT=https://your-domain/api/contact`.

## Run and verify

```bash
flutter pub get
flutter run -d chrome
flutter analyze
flutter test
flutter build web --release --base-href /my_portfolio/
```

Pushing to `main` deploys to GitHub Pages through
`.github/workflows/deploy-pages.yml`. Pull requests build but do not deploy.

## Structure

```text
lib/main.dart                   Entry point
lib/portfolio_app.dart          App shell, theme mode, header, page order
lib/portfolio_data.dart         All content and the project registry
lib/contact_form_service.dart   Contact form forwarding
lib/ui/tokens.dart              Palette, type helpers, theme
lib/ui/common.dart              Focusable buttons, links, section layout
lib/ui/hero.dart                Hero and the build run
lib/ui/projects.dart            Project rows, stage strip, details dialog
lib/ui/sections.dart            Experience, results, education, contact
lib/ui/contact_dialog.dart      Message form
lib/platform/                   Opens links in a new tab with noopener
web/                            HTML shell, CV file, icons
```

Images from the previous design (portraits, N_S_I logo, tool icons) remain in
`assets/` but are no longer bundled.
