# Build the APK in the cloud with GitHub (no local install)

This route compiles the APK entirely on GitHub's servers. You only upload files
and download the result.

## Steps

1. Create a free account at https://github.com and sign in.

2. Click **New repository**, give it any name, leave it empty, and create it.

3. On the repo page, click **uploading an existing file**, then drag in the
   contents of this `budget_app` folder (including the hidden `.github` folder
   that holds the workflow). Commit the upload.

   - Tip: the `.github/workflows/build.yml` file is already included in this
     project, so you don't need to create it yourself.

4. The build starts automatically. Open the **Actions** tab and wait a few
   minutes for the run to finish with a green check.

5. Click into the finished run, scroll to **Artifacts**, and download
   **app-release-apk**. Unzip it to get `app-release.apk`.

6. Move that file to your phone, tap it, allow "install from unknown sources",
   and install.

## Note

The code has not been compile-tested. If the Actions run fails (red X), open the
failed step, copy the error text, and send it to whoever is helping you so the
source can be fixed. This usually takes one or two rounds.
