# APS GDS @ Global Physics Summit 2027 — Interactive R/Rmd Tutorial in the Cloud

### Run RStudio-based R Markdown notebooks in a browser — GitHub Codespaces + GitHub Copilot — no local installs for anyone

**Course:** [Data Science and AI for Physics: From Physics Principles to Scientific Applications](https://summit.aps.org/smt/2027/events/EVSA-N98) (APS Group on Data Science short course, TCIU/Spacekime analytics; organizer: [Ivo D. Dinov, SOCR](https://socr.umich.edu/people/dinov/))
**When/where:** Saturday, April 10, 2027, APS Global Physics Summit — Georgia World Congress Center / Omni Atlanta / Signia by Hilton campus, Atlanta, GA (confirm the final schedule in the official APS program)
**Materials:** end-to-end R Markdown notebooks from the SOCR TCIU/Spacekime collection, e.g., the Kepler KPT Validation notebook (`notebooks/Kepler_KPT_Implementation_V5.Rmd`), rendered reference at <https://socr.umich.edu/TCIU/HTMLs/Kepler_KPT_Implementation_V5.html>

This README has two audiences and two parts:

| You are... | Read |
|---|---|
| An **organizer** building, provisioning, and testing the tutorial | **Part A** (below) |
| A **student/attendee** who just wants to run it today | **Part B** |
| Anyone hitting an error | **Part C** (troubleshooting + FAQ) |

---

## START HERE — the 30-second orientation (read this first)

Every student gets a fully
provisioned, identical R environment in ~60–90 seconds by clicking two
buttons — no R, no RStudio, no LaTeX, no packages installed on their laptops.
GitHub **Codespaces** runs the environment; GitHub **Copilot** assists inside
the VS Code editor (explains chunks, writes/edits code, and can even knit the
notebook for you in agent mode). The notebooks themselves execute in the
cloud R engine — Copilot is the lab partner, the Codespace is the lab.

### Repository strategy (what lives where)

Under the **APS-GDS organization** (<https://github.com/APS-GDS>) you will
have exactly two kinds of things:

1. **`APS-GDS/Events`** — a lightweight *index + governance* repository,
   created once, that prospectively manages all annual events (index table,
   naming convention, provisioning checklist). **Yes, create this first.**
   Its README is included in this kit (`events-repo/README.md`).
2. **One repository per tutorial**, e.g.
   **`APS-GDS/GPS-2027-Spacekime-Analytics`** — this repository. It is
   self-contained: devcontainer, setup scripts, notebooks, and this README.
   Students only ever interact with these event repositories.

GitHub *Projects* (kanban boards) are optional planning tools; students
interact with *repositories*. Keep one repo per tutorial: smaller repos
start faster, environments stay isolated per topic, and each year's repo
becomes a frozen, citable archive.

### Architecture

```
APS-GDS (GitHub Organization)
├── Events/                          <- index + governance (one-time; links all events)
│
└── GPS-2027-Spacekime-Analytics/    <- THIS tutorial repository (the tutorial kit)
    ├── .devcontainer/devcontainer.json   <- builds each student's cloud environment
    ├── setup/                            <- provisioning + test scripts
    │   ├── post-create.sh
    │   ├── install-packages.R
    │   └── test-environment.R
    ├── notebooks/
    │   ├── 00_Environment_Test.Rmd       <- student self-check (start here)
    │   └── Kepler_KPT_Implementation_V5.Rmd  <- the main tutorial notebook
    ├── .gitignore
    └── ReadMe.md                         <- this file
    └── (data caches, more notebooks you add later)

Student's laptop (any OS, any browser, nothing installed)
  └── GitHub repo URL  ->  [ <> Code  ->  Codespaces  ->  Create new codespace ]
        └── personal cloud container, ready in ~60–90 s from the prebuild:
              ├── VS Code in the browser  (Copilot Chat, completions, agent mode)
              └── RStudio Server in a browser tab  (port 8787, auto-opened)
                    R 4.5 + tidyverse + all course packages + Python/lightkurve
```

### File placement map (exactly where everything is deposited)

| File in this kit | Deposit at (repo root = top of the tutorial repo) | Purpose |
|---|---|---|
| `ReadMe.md` | repo root (GitHub renders both `ReadMe.md` and `README.md`) | this guide |
| `.devcontainer/devcontainer.json` | `.devcontainer/devcontainer.json` | **the heart of the system**: defines the cloud environment, starts RStudio, installs Copilot extensions |
| `setup/post-create.sh` | `setup/post-create.sh` | runs automatically on first creation/prebuild: OS libs, R packages, lightkurve, smoke test |
| `setup/install-packages.R` | `setup/install-packages.R` | the editable list of course R packages |
| `setup/test-environment.R` | `setup/test-environment.R` | PASS/FAIL environment self-test |
| `notebooks/00_Environment_Test.Rmd` | `notebooks/00_Environment_Test.Rmd` | student-facing 5-minute self-check |
| `notebooks/Kepler_KPT_Implementation_V5.Rmd` | `notebooks/Kepler_KPT_Implementation_V5.Rmd` | the main tutorial notebook (current V5 from socr.umich.edu) |
| `.gitignore` | repo root | keeps R history/cache junk out of commits |
| `events-repo/README.md` | the **separate** `APS-GDS/Events` repository root | index + governance for all annual events |

---

## PART A — Organizers: build, provision, and test (do once, ~90 minutes)

### A1. One-time organization setup (org owner, ~15 min)

#### A1.1 Create the Events index repository

1. Go to <https://github.com/organizations/APS-GDS/repositories/new> (or
   top-right **+** → **New repository**).
2. **Owner:** `APS-GDS`. **Name:** `Events`. **Visibility:** Public.
   Check **"Add a README file"** → **Create repository**.
3. Open the README → pencil (edit) icon → replace its content with the file
   `events-repo/README.md` from this kit → **Commit changes**.
4. (Optional, later) Mark it a **Template repository** in its Settings so
   future event repos can be spawned with one click.

#### A1.2 Codespaces: nothing to switch on for a public tutorial repo

Because the tutorial repository will be **public**, no organization Codespaces
settings are strictly required: every attendee (no org membership needed)
creates a Codespace that bills to **their own personal free allowance**
(see FAQ C-2 for the arithmetic — a half-day session fits comfortably).

If you *do* want the organization to sponsor costs (e.g., private repos,
larger machines, or to guarantee capacity), go to
**Organization → Settings → Codespaces**: enable members to create
Codespaces on organization-owned repositories, restrict allowed machine
types (2-core is plenty for R), set a shorter container retention period,
and set a spending limit under **Billing**. Labels shift over time as GitHub
updates the UI; the settings are all under *Settings → Codespaces*.

#### A1.3 Plan Copilot access (pick per audience; you can mix)

| Option | How | Cost (as of writing) | Best for |
|---|---|---|---|
| **Students bring Copilot Free** | each student enables it: <https://github.com/settings/copilot> | free, limited completions/chat per month | public tutorial — simplest, zero admin |
| **GitHub Education** | students verify status at <https://education.github.com> | free Copilot Pro for verified students | students with academic affiliation |
| **Org-provided seats** (Copilot Business) | **Organization → Settings → Copilot → Access**: grant seats to members | per-seat/month (see GitHub pricing) | instructors, TAs, org members |

Tell students in advance which path applies (Appendix B email does this).
**The tutorial works fully without Copilot** — it is an assistance layer, not
a dependency, so nobody is blocked on a license.

#### A1.4 (Optional) Organization profile README

Create a repo named `APS-GDS/.github` with a README describing the group and
linking `Events` — it renders on the org home page.

### A2. Build this tutorial repository (~20 min of clicking)

#### A2.1 Create the repository

1. **+** → **New repository** (while logged in with rights in `APS-GDS`).
2. **Owner:** `APS-GDS`. **Name:** `GPS-2027-Spacekime-Analytics`
   (or your preferred `<MEETING>-<YEAR>-<TOPIC-SLUG>`; keep the convention in
   the Events README).
3. **Visibility: Public** (required for the zero-friction student path).
4. Check **"Add a README file"** → **Create repository**.
5. Open the new README → edit → replace with this kit's `ReadMe.md` → commit.

#### A2.2 Deposit the kit files

**Method 1 — web UI (no git needed).** On the repo page:

1. **Add file → Upload files** → drag in `ReadMe.md`, `setup/`, and
   `notebooks/` from the kit. Skip `events-repo/` (that belongs in the
   separate Events repository) and the hidden files (`.devcontainer/`,
   `.gitignore`), which browser drag-and-drop sometimes misses — those are
   created in the next step → **Commit changes**.
2. For hidden paths the drag-and-drop may skip, create them directly:
   **Add file → Create new file** → type the full path
   `.devcontainer/devcontainer.json` (typing `/` creates the folder) →
   paste the file's content → **Commit changes**. Do the same for
   `.gitignore`.

**Method 2 — git CLI (recommended; handles dotfiles cleanly).**

```bash
git clone https://github.com/APS-GDS/GPS-2027-Spacekime-Analytics.git
cd GPS-2027-Spacekime-Analytics
# copy the entire kit contents into this folder (ReadMe.md, .devcontainer/,
# setup/, notebooks/, .gitignore) — but NOT events-repo/
git add -A
git commit -m "Initial deployment: devcontainer, setup scripts, notebooks, ReadMe"
git push origin main
```

#### A2.3 What each piece does (so you can extend it later)

| Piece | What it does |
|---|---|
| `.devcontainer/devcontainer.json` | Base image `ghcr.io/rocker-org/devcontainer/r-ver:4.5` (R + Posit binaries) + features: **rstudio-server** (RStudio in the browser, started by `postAttachCommand: rserver` on port 8787), **pandoc** (knit to HTML), **python** (reticulate/lightkurve path) + VS Code extensions (Copilot, Copilot Chat, R, R debugger) |
| `setup/post-create.sh` | First-create hook: installs OpenGL libs (for rgl 3D), runs the R package script, pip-installs `lightkurve`, runs the smoke test |
| `setup/install-packages.R` | The one place to list course R packages (idempotent, prefers Posit Linux binaries) |
| `setup/test-environment.R` | 10 automated checks incl. a real end-to-end knit; exits non-zero on critical failures so prebuild logs surface problems |
| `notebooks/00_Environment_Test.Rmd` | Student-facing self-check incl. Copilot first contact |
| `notebooks/Kepler_KPT_Implementation_V5.Rmd` | The main tutorial (kime-phase tomography validation on Kepler stellar light curves) |

**To add more of your TCIU notebooks later:** drop the `.Rmd` into
`notebooks/`, add any new packages to `setup/install-packages.R`, re-run the
A3 test checklist, and commit. That is the entire maintenance cycle.

### A3. Test before announcing (the must-do checklist)

Do every step yourself, in order. Expect ~10 min of waiting on the first
build; every later build (and all students, thanks to prebuilds) is fast.

| # | Test | Expected result |
|---|---|---|
| T1 | Repo page → green **`<> Code`** button → **Codespaces** tab → **Create new codespace** (main, default 2-core) | "Setting up your codespace" screen; first build ~5–15 min (image pull + features + `post-create.sh`) |
| T2 | After the VS Code web editor opens | A browser tab automatically opens **RStudio Server** (forwarded port 8787). If not: **PORTS** tab (bottom panel) → the row labeled *RStudio Server* → globe icon **Open in browser** |
| T3 | In the VS Code **TERMINAL**: `Rscript setup/test-environment.R` | A table where every **critical** row says **PASS** (Python/lightkurve rows are informational). End-to-end knit row = PASS proves HTML rendering works |
| T4 | Knit the self-test: open `notebooks/00_Environment_Test.Rmd` in RStudio → **Knit** button (or run `Rscript -e 'rmarkdown::render("notebooks/00_Environment_Test.Rmd")'`) | An HTML page with the package table, a ggplot, an interactive plotly, and a rotatable 3D rgl surface |
| T5 | Run the main notebook top-to-bottom in RStudio: open `notebooks/Kepler_KPT_Implementation_V5.Rmd`, run chunks in order (`libraries` → `simulation-framework` → algorithms → `kepler-data-functions` → ...) | Chunks execute; plots appear. **Note:** chunk `download-real-kepler-unified` downloads real NASA Kepler light curves and takes 5–20 min the first time; it then caches to `kepler_lightcurves_100.rds` |
| T6 | Test Copilot: click the Copilot icon (top toolbar) → sign in with GitHub → try: *"Explain this notebook at a high level"*; *"What does the chunk 'kpt-fft-algorithm' enforce Hermitian symmetry for?"*; in agent mode: *"Knit notebooks/00_Environment_Test.Rmd and tell me if any check failed"* (approve the terminal command it proposes) | Explanations grounded in the open file; agent mode runs `Rscript` for you after you approve |
| T7 | Stop and restart your codespace (<https://github.com/codespaces> → your codespace → **Stop**, then reopen; or the RStudio URL directly) | Restart takes well under a minute; port 8787 comes back automatically |
| T8 | Fresh-account test: from a personal GitHub account with **no** APS-GDS membership, create a codespace from the public repo | It works, no membership prompt; that is the exact student experience |
| T9 | Load test: ask 2–5 colleagues to create codespaces simultaneously | All succeed within a few minutes (with prebuilds on, each is <90 s) |
| T10 | (Before the session) Warm the data cache — see A4.3 | Students' Kepler data chunk loads instantly |

If T2 fails: run `rserver` manually in the terminal and see Part C.
If T3 shows FAILs: re-run `bash setup/post-create.sh`, then re-test; the
report table names the missing pieces.

### A4. Provision for the day (1–2 weeks before)

#### A4.1 Enable prebuilds (the single biggest student-experience win)

**Repo → Settings → Codespaces → Prebuilds → Set up prebuild** (wording
varies slightly over time):

* Branch: `main`
* Machine: **4-core/16 GB** (builds finish faster; students still get 2-core)
* Triggers: **push to `main`** + **every 6 hours** (keeps it warm)
* Watch the prebuild status until it reports ready/green.

With a healthy prebuild, students skip the entire package-install wait:
codespace creation drops to ~60–90 seconds. Whenever you change
`setup/install-packages.R` or the devcontainer, the prebuild rebuilds
automatically on the next push.

#### A4.2 Cap costs (org policies, optional for a public repo)

Under **Organization → Settings → Codespaces**: restrict machine types to
2-core, shorten the default retention/deletion window (e.g., 3–7 days), and
set spending limits if the org ever pays. For the public-repo model, each
student's own free allowance covers the session (FAQ C-2) — the org pays
nothing but the prebuild compute, which is minutes per rebuild.

#### A4.3 Warm the data cache (strongly recommended)

The Kepler notebook's download chunk takes 5–20 minutes live. Warm it once:

1. In your tested codespace (or any machine with R), run the chunk
   `download-real-kepler-unified`; it writes `kepler_lightcurves_100.rds`.
2. Commit that file **both** to the repository root and to `notebooks/`
   (interactive chunk runs look in the repo root; knits look in
   `notebooks/`) — it is only a few MB. Do **not** uncomment `*.rds` in
   `.gitignore`.
3. Result: students' chunk finds the cache and completes in seconds.
   (Anyone who wants fresh data can delete the cache file and re-run.)

Optionally also commit knitted HTML copies of each notebook so attendees
(and anyone without a Codespace) can read the full rendered tutorial
statically — your socr.umich.edu hosted versions work too; link them in
the course page.

#### A4.4 Wire up the sign-up path

* Add the event row to the `Events` index repository.
* Put the direct repository URL on the APS GDS program page, the SOCR
  session page, and the session slides.
* Send the pre-flight email (Appendix B) ~1 week before, and again 24 h
  before: GitHub account required, Copilot optional and how to enable it,
  "bring a laptop and a browser".

### A5. Day-of-session runbook (organizers)

1. **T-15 min:** confirm the prebuild is green; open the repo URL on the
   room screen; print/distribute the Part B quick-start.
2. **T+0–10 min:** everyone creates their codespace (staggered by row if
   Wi-Fi is tight); helpers circulate. The RStudio tab opening is the
   visible "it works" signal.
3. **Agenda skeleton** (adapt to your four-part course): self-test notebook
   (10 min) → theory with slides → notebook chunks driven by the instructor
   on screen while students follow in their own codespace → Copilot-assisted
   exploration breaks → wrap-up.
4. **Fallback ladder**, in order: (a) re-create the codespace; (b) resume
   the existing one; (c) follow the pre-knitted HTML on the projector and
   pair up; (d) one volunteer shares a codespace on the big screen.
5. **End of session:** remind students to delete their codespace
   (<https://github.com/codespaces> → delete) if they do not want to keep
   it — or keep it running to finish exercises later; it persists with
   their account, not with the org.

---

## PART B — Students: run the tutorial in your browser (no installs)

### B0. What you need

* A laptop (Windows/Mac/Linux/Chromebook all work) with a current browser.
* A **free GitHub account** (create one at <https://github.com/signup> in
  about two minutes — you can do this during the session, but earlier is
  better).
* That is all. No R, no RStudio, no packages, no admin rights needed.
* **Optional:** GitHub Copilot (free tier at
  <https://github.com/settings/copilot>, or free Pro if you verify as a
  student at <https://education.github.com>). Everything works without it.

### B1. Launch your workspace (~2 minutes)

1. Open the tutorial repository link given by the instructors
   (`https://github.com/APS-GDS/GPS-2027-Spacekime-Analytics`).
2. Click the green **`<> Code`** button → **Codespaces** tab →
   **Create new codespace**.
3. In about a minute the web VS Code editor opens, and a second browser
   tab opens automatically: **RStudio Server** — your familiar IDE, in the
   cloud. Keep both tabs; you will use both.
   (RStudio tab missing? See B7.)

### B2. Orient yourself (2 minutes)

| Thing | Where | What it is for |
|---|---|---|
| Files (Explorer) | left sidebar in VS Code, or RStudio's Files pane | `notebooks/` contains everything you will run |
| VS Code tab | first browser tab | Copilot lives here (top toolbar icon) |
| RStudio tab | second browser tab (port 8787) | knitting, console, plots — the RStudio you know |
| TERMINAL / PORTS | bottom panel in VS Code | terminal for commands; PORTS shows the *RStudio Server* link to reopen it |

Both tabs edit the **same files in the same machine** — switch freely.

### B3. Run the self-check (5 minutes)

Open `notebooks/00_Environment_Test.Rmd`:

* **In RStudio:** click the green triangle on each gray chunk (or
  `Ctrl/Cmd+Enter` inside it), or press **Knit** to run everything.
* **In VS Code:** click **Execute Cell** above each chunk, or the **Render**
  button.

You should get: a package table where everything says `TRUE`, a scatter
plot, an interactive plotly you can hover/zoom, a 3D surface you can rotate,
and a note about Python. If anything fails, flag a helper — that is exactly
what this notebook is for.

### B4. Run the main tutorial

Open `notebooks/Kepler_KPT_Implementation_V5.Rmd` and work top-to-bottom:

1. Chunks `libraries`, `helper-functions`, `simulation-framework`,
   `kpt-gem-algorithm`, `kpt-fft-algorithm` — definitions and simulations.
2. `kepler-data-functions` and `download-real-kepler-unified` — real NASA
   Kepler data. **If the instructor committed the cache
   (`kepler_lightcurves_100.rds`), this chunk finishes in seconds;**
   otherwise it downloads live for 5–20 minutes — start it, keep working on
   other chunks, or lower `n_stars`.
3. `kpt-matrix`, `real-kepler-fit`, `real-kepler-summary`, then the
   prediction/validation chunks — the payoff plots.

Run **interactively chunk-by-chunk** rather than knitting the whole
notebook (a full knit re-runs everything and takes a long while). Knit a
copy at the end if you want a self-contained HTML to take home.

### B5. Use Copilot as your lab partner (optional)

Open Copilot Chat (icon in the top toolbar of the VS Code tab; sign in once
with GitHub) and try, with the notebook open in the editor:

* *"Explain the KPT-GEM and KPT-FFT chunks in plain language."*
* *"In chunk 'real-kepler-fit', what does each fitted quantity represent physically?"*
* *"The chunk 'kpt_predict_test_real' ran slowly. Which lines dominate the
  computation time, and what would you change to speed it up?"*
* *"Add a new chunk after 'real-kepler-summary' that overlays the recovered
  phase distribution with the true one."*
* Agent mode (if your Copilot plan includes it): *"Knit this notebook to
  HTML and tell me which chunks, if any, threw errors."* — review and
  approve the command it proposes in the terminal.

**Keep Copilot honest:** it can misread physics. Verify anything that
matters with the instructors, the notebook text, or the course references.

### B6. Save your work

* Your codespace keeps everything (files, knitted HTML, console state) —
  it lives at <https://github.com/codespaces> under YOUR account. Stop it
  when you leave; resume anytime.
* To take a file home: right-click it in the Explorer → **Download**
  (e.g., the knitted `Kepler_KPT_Implementation_V5.html`).
* You **cannot** push to the tutorial repository — you do not have write
  access, by design. Your copy is your codespace.
* Done forever? Delete the codespace at <https://github.com/codespaces>
  to free your storage quota.

### B7. Troubleshooting (students)

| Symptom | Fix |
|---|---|
| No RStudio tab | VS Code → bottom **PORTS** tab → row *RStudio Server* (8787) → globe icon. Still nothing? Wait 60 s (server starts on connect), reload; as a last resort run `rserver` in the terminal |
| Copilot says I do not have access | Sign in from the Copilot icon; if you have no plan, enable the free tier at <https://github.com/settings/copilot> (or via GitHub Education). **All tutorial steps work without Copilot** |
| "Create new codespace" fails | Make sure you are signed in to GitHub; check <https://github.com/settings/billing> (codespaces free allowance); try the 2-core machine |
| Chunk takes forever (`download-real-kepler-unified`) | It downloads real satellite data (5–20 min) unless pre-cached — start it and continue other chunks, or reduce `n_stars` |
| 3D rgl plot is blank | Your browser blocked WebGL: enable hardware acceleration (browser settings), or update the browser; the knitted HTML version uses WebGL too |
| Knit button missing in VS Code | Use the RStudio tab to knit, or run in the terminal: `Rscript -e 'rmarkdown::render("notebooks/00_Environment_Test.Rmd")'` |
| Random package error | In the terminal: `Rscript setup/install-packages.R`, then re-run the chunk |
| Out of storage / old codespaces piling up | Delete old ones at <https://github.com/codespaces> |

---

## PART C — Troubleshooting & FAQ (organizers + students)

### C1. Organizer-facing fixes

| Symptom | Cause | Fix |
|---|---|---|
| Codespace creation fails, mention of user/remote user | image default-user mismatch after rocker base changes | Test on a fresh codespace; if a `remoteUser`-style error appears, remove/adjust the user in `devcontainer.json` and re-prebuild |
| `post-create.sh` fails in the middle, log mentions `sudo` | image variant without passwordless sudo | Remove the `sudo` prefixes in `post-create.sh` (the rocker images normally have sudo; base-image changes are the usual culprit) |
| RStudio reachable but blank/502 | `rserver` still booting | Wait 30–60 s and reload; check the PORTS tab; re-run `rserver` in a terminal |
| Prebuild stuck/red | a post-create step exits non-zero (e.g., a package vanished from CRAN) | Open the prebuild log (Settings → Codespaces → Prebuilds); fix the package list in `setup/install-packages.R`; push; the prebuild retriggers |
| `py_module_available("lightkurve")` FALSE | pip install blocked (PEP 668) or feature ordering | Harmless — Kepler notebook auto-falls back to pure-R MAST; if you want lightkurve, try `python3 -m pip install --break-system-packages lightkurve` |
| Everything worked yesterday, broken today | floating image tag or CRAN churn | Pin `image:` to an exact R version tag (already done: `r-ver:4.5`); optionally pin a Posit snapshot date in `install-packages.R` instead of `latest` |
| Startup too slow without prebuilds | no prebuild configured | Do A4.1 — this converts a 5–15 min first build into a 60–90 s start |

### C2. FAQ

**Who pays for what?** Public repo + student's own account: the student's
free Codespaces allowance (GitHub Free personal accounts include a monthly
core-hour + storage allowance — a 4-hour tutorial on the default 2-core
machine uses roughly 8 core-hours, a small fraction of it; current numbers
at <https://docs.github.com/billing>). The organization pays only for its own
prebuild compute (minutes per rebuild) — or for member codespaces if you
opt into org billing.

**Can students really attend with zero preparation?** Yes: a browser and a
GitHub account created even at the door. The pre-flight email (Appendix B)
just smooths the first 10 minutes and the optional Copilot setup.

**Why Codespaces and not mybinder.org / Google Colab / Posit Cloud?**
Binder: free, no-sign-in, but no Copilot, small memory, and no persistence.
Colab: Python-centric, R/RStudio awkward. Posit Cloud: great R support but
seat-limited and no Copilot. Codespaces is the only path that gives
RStudio + Copilot + persistent personal copies + org-level governance in
one place.

**Does it work on tablets/phones/Chromebooks?** Chromebooks: yes.
Tablets: typing R is painful but reading/knitting works. Phones: use only
as a fallback screen.

**Is Copilot really "running" the notebooks?** Precisely: the **Codespace**
runs R; Copilot assists you (explains, edits, and in agent mode executes
terminal commands you approve, including knitting). This is the honest
version of "run the Rmd notebooks via Copilot."

**What if 200+ people create codespaces at once?** Prebuilds scale
per-user; the room Wi-Fi is usually the bottleneck, hence the staggered
start and the fallback ladder in A5.

**Private repo instead?** Possible: org Settings → Codespaces policies +
outside-collaborator access + spending limits; students then consume org
billed compute. More admin, zero upside for a public tutorial.

**A prompt asks whether I "trust" this repository/devcontainer.** Normal
GitHub safety prompt for devcontainer-based repos: choose **Trust** (you
may see it only when forking); org repos normally open trusted.

**Where does the knitted HTML go?** Next to its `.Rmd` (e.g.,
`notebooks/Kepler_KPT_Implementation_V5.html`) inside your codespace;
download it via the Explorer.

**Can I reuse this pattern for my own research repo?** Yes — copy
`.devcontainer/` and `setup/` (they are generic R scaffolding) and edit the
package list. That is the point of the Events/kit structure.

---

## Appendix A — Key configuration (copy-paste reference)

The files below ship **in this repository** (and in the tutorial kit ZIP):
`.devcontainer/devcontainer.json`, `setup/post-create.sh`,
`setup/install-packages.R`, `setup/test-environment.R`,
`notebooks/00_Environment_Test.Rmd`, `notebooks/Kepler_KPT_Implementation_V5.Rmd`,
`.gitignore`, and — for the separate Events repo — `events-repo/README.md`.

**`.devcontainer/devcontainer.json`** (the heart of the system):

```json
{
  "name": "APS-GDS GPS-2027 Spacekime (R 4.5 + RStudio Server + Copilot)",
  "image": "ghcr.io/rocker-org/devcontainer/r-ver:4.5",
  "features": {
    "ghcr.io/rocker-org/devcontainer-features/rstudio-server": {},
    "ghcr.io/rocker-org/devcontainer-features/pandoc:1": {},
    "ghcr.io/devcontainers/features/python:1": {}
  },
  "forwardPorts": [8787],
  "portsAttributes": {
    "8787": { "label": "RStudio Server", "onAutoForward": "openBrowser" }
  },
  "postCreateCommand": "bash setup/post-create.sh",
  "postAttachCommand": { "rstudio": "rserver" },
  "customizations": {
    "vscode": {
      "extensions": [
        "GitHub.copilot", "GitHub.copilot-chat",
        "REditorSupport.r", "rdebugger.r-debugger"
      ],
      "settings": { "r.consolePath": "arf", "r.bracketedPaste": true }
    }
  }
}
```

Why these choices: `r-ver:4.5` is R on Ubuntu LTS with Posit binary
packages configured (fast installs); the **rstudio-server** feature installs
RStudio Server in single-user mode with a `rserver` launcher that works in
Codespaces (no systemd needed); **pandoc** enables HTML knitting; **python**
enables the `reticulate`/`lightkurve` fast path; the extension list
pre-installs Copilot + R tooling so students only sign in. Verified against
the rocker project documentation: <https://github.com/rocker-org/devcontainer-features>.

## Appendix B — Pre-flight email to students (template)

> **Subject: APS GDS 2027 tutorial — do these 2 things before Saturday**
>
> Hi all — Saturday's session is hands-on, but you will not install
> anything: R, RStudio, and all packages run in your browser via GitHub
> Codespaces.
>
> **1) (Required) Create a free GitHub account** — 2 minutes:
> <https://github.com/signup>
>
> **2) (Optional, recommended) Activate GitHub Copilot free tier** — so you
> have an AI lab partner in the session: <https://github.com/settings/copilot>
> (students with academic status can verify at <https://education.github.com>
> for more capacity).
>
> Bring a laptop with a current browser (Chrome/Edge/Firefox) and your
> charger. Everything else happens in the cloud; no prep work, no installs,
> no admin rights needed. See you Saturday!
>
> — The APS GDS tutorial team

## Appendix C — Day-of-session checklist (printable)

```
T-7 days  [ ] Pre-flight email sent        [ ] Repo link on program page/slides
T-2 days  [ ] Prebuild green               [ ] Data cache committed (A4.3)
          [ ] Fresh-account test passed (T8)   [ ] Room Wi-Fi + power strips
T-1 day    [ ] Reminder email sent         [ ] Knitted HTMLs posted as fallback
Session   [ ] Repo URL on room screen      [ ] 1 helper per ~15 students
          [ ] Students launch codespaces (staggered)
          [ ] Fallback ladder rehearsed (A5)
Close     [ ] Feedback poll                [ ] Update Events index row
          [ ] Archive decision made (read-only vs. keep codespaces alive)
```

## Appendix D — References

* APS GDS program and tutorials: <https://engage.aps.org/gds>
* SOCR session announcement (schedule, logistics, course coverage):
  <https://wiki.socr.umich.edu/index.php/SOCR_News_APS_GPS_2027>
* SOCR TCIU materials: <https://socr.umich.edu/TCIU/> — Kepler KPT V5
  rendered: <https://socr.umich.edu/TCIU/HTMLs/Kepler_KPT_Implementation_V5.html>
* GitHub Codespaces docs: <https://docs.github.com/codespaces> — billing:
  <https://docs.github.com/billing>
* Dev Containers specification: <https://containers.dev/>
* rocker devcontainer images & features (R in Codespaces):
  <https://github.com/rocker-org/devcontainer-images> and
  <https://github.com/rocker-org/devcontainer-features>
* GitHub Copilot docs: <https://docs.github.com/copilot> — free tier
  enrollment: <https://github.com/settings/copilot> — GitHub Education:
  <https://education.github.com>
* Pricing/billing figures in this README reflect published GitHub pricing at
  the time of writing; always confirm current numbers at
  <https://github.com/pricing>.
