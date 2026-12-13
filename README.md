# Mashrafi Elahi — Paper / Night Editorial Portfolio

**Live:** https://mashrafi-elahi.github.io/my_portfolio/

A responsive Flutter Web portfolio for Mashrafi Elahi: full-stack engineer,
final-year CSE student, and CTF player with Null Script Infiltrators (N_S_I).

Paper and Night are the two color themes. Glass is an independent material
toggle over either theme. Enabling it does not recolor the page or permanently
frost the interface. Pointer movement or touch/drag drives one organic ink-ripple
position across every content region. The moving shape locally reveals the
archived Cyber theme from the original portfolio: near-black surfaces, neon
green type, yellow and magenta accents, and scanlines. In the hero, the formal
cutout exists inside that reveal, so the idle hero remains casual. The contour
is deliberately irregular rather than a circular cursor bubble, and it never
opens the terminal automatically. N_S_I identity and artwork stay in the
dedicated team section.

<!-- TODO(launch): Promote CVHere into Selected work and add “Co-founder,
Xerzen Studio” only after their public launches. -->

## Working interactions

- Switch between Paper and Night without changing the selected material.
- Toggle **Glass** independently on or off over either base theme.
- Move the pointer across any content section, or press/drag on touch, to move
  the same organic Cyber ripple through the page. Exit/release restores the
  uninterrupted Paper/Night design.
- Reveal the formal portrait only where the Cyber ripple crosses the hero.
- Browse **Current signals** sideways with drag/swipe or restrained arrow
  controls for current product, hackathon, and academic activity.
- Open each project in an in-app preview before choosing its live URL or source.
- Open **Mail me** to send a private message with visitor email, topic, and
  details without exposing the recipient address.
- Press `T` to open the terminal and `Shift+T` to switch Paper/Night.
- Terminal commands include `help`, `projects`, `glass`, `contact`, `nsi`, `github`, `linkedin`, and `theme`.
- Header navigation, mobile navigation, project actions, social links, and contact buttons are functional.

Open a specific combination with `?theme=paper`, `?theme=midnight`, and the
optional `&view=glass`. Legacy `?mode=paper`, `?mode=midnight`, and
`?mode=glass` links are still accepted.

## Project registry

Projects live in one list: `PortfolioData.projects` in `lib/portfolio_data.dart`.

Add a project with the reusable helper:

```dart
projectPreview(
  number: '04',
  title: 'New project',
  description: 'What it does and why it matters.',
  stack: <String>['Flutter', 'Supabase'],
  year: '2026',
  status: 'Updating',

  // Everything below is optional.
  imagePath: 'assets/images/new_project.png',
  liveUrl: 'https://example.com',
  liveLabel: 'OPEN LIVE',
  repoUrl: 'https://github.com/user/repo',
  codeImagePath: 'assets/images/code_preview.png',
  backend: const BackendPreview(
    title: 'Architecture',
    summary: 'A compact technical explanation.',
    points: <String>['Auth', 'API', 'Storage'],
  ),
)
```

Omit `imagePath` to get generated project art. Omit `liveUrl` when a deployment
is unavailable or being updated; the modal simply hides the live button.

Current highlighted work:

- CityCascade AI — source plus hackathon case study; no unverified deployment button.
- DoctorDesk — real project screenshot, working Firebase frontend URL, and source.
- CVHere — an in-development Flutter résumé-hosting product linked from the
  Current signals rail; no unverified live deployment button.

## Current signals registry

The horizontal activity rail reads `PortfolioData.currentSignals` from
`lib/portfolio_data.dart`. It currently carries CVHere product development,
the CityCascade AI hackathon case study, and the BUP undergraduate track.

Add a future activity by inserting one factual `PortfolioSignal`:

```dart
PortfolioSignal(
  kind: 'WRITE / BLOG',
  title: 'Your published article',
  summary: 'One clear sentence about what a visitor will learn.',
  period: 'PUBLISHED',
  url: 'https://your-public-url.example',
  actionLabel: 'READ ARTICLE',
),
```

Use the same shape for a real CTF result, hackathon, or academic artifact.
Do not add a URL or action label until the destination is public.

Keep Blog absent until a real article has a public title and URL. Add a
dedicated Academic section later only when there is enough material beyond the
degree itself, such as research, a thesis, awards, publications, or selected
coursework with artifacts.

## Private contact forwarding

The **Mail me** form posts to Web3Forms and forwards submissions to the inbox
registered to its access key. The deployed UI and request contain no recipient
email address. Visitor `email`, `topic`, and `details` are forwarded, and the
visitor email becomes the reply address.

1. Create a free access key at [Web3Forms](https://web3forms.com/).
2. Register the inbox that should receive portfolio messages.
3. Enable domain restriction for the deployed portfolio domain.
4. Build with the public form key:

```bash
flutter build web --release \
  --dart-define=WEB3FORMS_ACCESS_KEY=your_access_key
```

The key is a public form identifier, not an inbox password. For a future custom
backend, override the endpoint with
`--dart-define=CONTACT_FORM_ENDPOINT=https://your-domain/api/contact`.
The request contract is JSON with `access_key`, `email`, `subject`, `message`,
`from_name`, and an empty `botcheck` field.

## Run

```bash
flutter pub get
flutter run -d chrome
```

## Verify and build

```bash
flutter analyze
flutter test
flutter build web --release
```

Deploy the generated `build/web/` directory to Firebase Hosting, GitHub Pages, Netlify, Vercel, Cloudflare Pages, or any static host. No paid API is required by the portfolio itself.

## Publish

Create an empty GitHub repository, then run:

```bash
git init
git add .
git commit -m "Launch portfolio"
git branch -M main
git remote add origin https://github.com/YOUR-USERNAME/YOUR-REPOSITORY.git
git push -u origin main
```

For a free Firebase Hosting deployment with the private contact form:

```bash
npm install -g firebase-tools
firebase login
flutter build web --release \
  --dart-define=WEB3FORMS_ACCESS_KEY=your_access_key
firebase init hosting
firebase deploy --only hosting
```

During `firebase init hosting`, select the Firebase project, use `build/web` as
the public directory, configure it as a single-page app, and do not overwrite
the generated `build/web/index.html`. Commit the created `firebase.json` and
`.firebaserc` files afterward.

## Project structure

```text
lib/main.dart                              Application entry point
lib/portfolio_app.dart                     Active UI, modes, previews, terminal
lib/portfolio_data.dart                    Identity, stack, and project registry
lib/contact_form_service.dart               Private contact form forwarding
lib/platform/                              Browser link helper
assets/images/about_portrait_cutout.png    Casual transparent portrait
assets/images/portrait_formal_cutout.png   Formal transparent portrait
assets/images/nsi_team_logo.png            N_S_I team mark
assets/images/project_doctordesk.png       Owned project screenshot
assets/icons/tools/                         Local brand SVG tool marks
web/                                       PWA metadata and hosting shell
```

The UI renders bundled SVG marks with `flutter_svg`. It has no paid service
dependency and no runtime icon CDN.
