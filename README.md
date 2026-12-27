# Build Loop on a paid Mac with Namespace

GitHub builds the Loop app for free, but during US business hours it often has no Mac available. **Most people should wait and build for free**, after about 8 pm US Eastern time.

If you can't wait, you can pay another company for the Mac that does the build. You still start every action from GitHub, the same way as before. These instructions use a company called Namespace, which works with personal and organization GitHub accounts.

> [!NOTE]
> This is experimental. LoopKit's own workflow files do not support it yet, so you need to copy a small change into your fork (step 3).

## Before you decide

> [!WARNING]
> **You are trusting another company with your secrets.** The Mac that does the build uses your Apple signing certificate, your Apple API key, your `MATCH_PASSWORD` and your `GH_PAT`. Someone with these could upload an app under your Apple Developer account or change your GitHub repositories.
>
> Namespace also asks for permission to manage settings in the repositories you select.
>
> LoopKit does not run, check or endorse this service. If you are not comfortable with this, use the free GitHub builds.

**Cost:** expect less than $1 for each build. A build in December 2026 took about 7 minutes, which is about 60 cents at $0.09 a minute. Yours may take longer. At that time, the Developer plan had no monthly fee and there was a 30-day free trial. Check the current [Namespace prices](https://namespace.so/pricing) first.

**TestFlight:** each build uploads a new version of Loop. Turn off automatic updates for Loop in TestFlight if you want to choose when to install it.

## 1. Connect GitHub to Namespace

1. Go to [Namespace](https://namespace.so), click **Login**, then choose to log in with GitHub.
2. In Namespace, open **GitHub Actions**.
3. Choose **Connect GitHub**.
4. If GitHub shows more than one account, choose the one that has your `LoopWorkspace` fork.
5. Choose **Only select repositories**, then select your fork of `LoopWorkspace`. Do not include your `Match-Secrets` repository.
6. Click **Install & Authorize**.
7. When you return to the Namespace page about getting GitHub connected, click **Continue**.

## 2. Create a profile

Namespace should take you straight to a new profile. If it does not, open the profiles under **GitHub Actions** and click **New Profile**.

Choose the operating system first, because the other options change to match it. Namespace may ask for the name first or last.

| Option | What to choose |
|:--|:--|
| OS & Architecture | Change this to macOS on Apple Silicon. It starts as Linux. |
| Resources | 6 vCPU, 14 GB RAM |
| SKU | Leave as `M4 Pro or better`. You do not need `M5 Max`. |
| macOS version | Change this to `Golden Gate` (macOS 27). It starts as `Tahoe`. |
| Packaged Xcodes | Leave as it is |
| Use bleeding-edge images | Leave off |
| Cache Volumes | **Turn this off.** It starts on. |
| Name | `loop` |

- Namespace puts `namespace-profile-` in front of the name. You cannot delete that part, and you need it in step 4.
- You cannot change the name later. If you make a mistake, create another profile.

When everything matches the table, create the profile.

## 3. Copy the changes into your fork

The changes are in the [`main-macos-runner`](https://github.com/elnjensen/LoopWorkspace/tree/main-macos-runner) branch of the `elnjensen` fork. It is Loop 3.14.16 with four workflow files edited. You bring it into your own `main` branch with a pull request that you open and merge yourself. If your `main` is older, this also updates it to 3.14.16.

1. Copy this address into your browser, and replace `YOUR-USERNAME` with your GitHub username or organization:

   ```
   https://github.com/YOUR-USERNAME/LoopWorkspace/compare/main...elnjensen:LoopWorkspace:main-macos-runner
   ```

2. **Check the boxes at the top of the page before you continue:**
   - **base repository** is **your** fork, not `LoopKit/LoopWorkspace`, and **base** is `main`
   - **head repository** is `elnjensen/LoopWorkspace`, and **compare** is `main-macos-runner`
3. Click **Create pull request**. On the next page, click **Create pull request** again.
4. Click **Merge pull request**, then **Confirm merge**.

**If you have customizations in `build_loop.yml`:** they are usually kept. If GitHub says there are conflicts, close the pull request without merging. Copy your customizations somewhere, remove them from `build_loop.yml`, repeat the steps above, then paste them back in.

**When you sync your fork later:** GitHub will say your branch is ahead of LoopKit's. That is expected. Choose **Update branch**, not **Discard commits**, which would remove these changes.

**If you build `dev`:** use this address instead, and check that **base** is `dev` and **compare** is `macos-runner`:

```
https://github.com/YOUR-USERNAME/LoopWorkspace/compare/dev...elnjensen:LoopWorkspace:macos-runner
```

## 4. Add the variable

1. In your fork, open **Settings**, then **Secrets and variables**, then **Actions**, then the **Variables** tab. This is the same place where you [added `ENABLE_NUKE_CERTS`](https://loopkit.github.io/loopdocs/browser/prepare-fork/#add-variable).
2. Add a new variable with this name:

   ```
   MACOS_RUNNER
   ```

3. Enter this value, which is the full name of your profile:

   ```
   namespace-profile-loop
   ```

4. Save the variable.

If you use an organization and add the variable there, set its repository access to **Selected repositories** and select `LoopWorkspace`.

## 5. Build

Run **4. Build Loop** as usual, and choose `main` (or `dev`, if that is the branch you changed). See [Build the App](https://loopkit.github.io/loopdocs/browser/build-yml/) in LoopDocs.

To check that it worked, open the **Build** job and look at **Set up job**. It should name a Namespace runner.

While the variable is set:

- `1. Validate Secrets`, `2. Add Identifiers` and `3. Create Certificates` also use the paid Mac.
- On `main`, the automatic Sunday builds use it too, so they cost money. To avoid that, delete the variable after each build.

## Go back to free builds

Delete the `MACOS_RUNNER` variable. Your next build uses the free GitHub Macs. You can leave the changes from step 3 in place.

If you are finished with Namespace, also remove its access: in GitHub, open **Settings** for your personal account or organization, find the installed GitHub Apps, and uninstall Namespace.

## If something goes wrong

| What you see | What to do |
|:--|:--|
| The job stays **Queued** for more than 10 minutes | Cancel the run. Check that `MACOS_RUNNER` is exactly `namespace-profile-loop`, that the profile is named `loop`, and that Namespace can access `LoopWorkspace`. |
| **Select Xcode version** fails | The Mac does not have the Xcode version that Loop needs. Delete `MACOS_RUNNER` and build with GitHub. |
| "was not acquired by Runner of type hosted" | The job used a GitHub Mac. Check that the variable is in the right repository, and that you finished step 3 for the branch you are building. |
| Any other error | See [Errors with Browser](https://loopkit.github.io/loopdocs/browser/bb-errors/) in LoopDocs. |
