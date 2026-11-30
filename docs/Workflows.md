# Workflows
## Build App
Location: `.github/workflows/build.yml`
* **Runs:** Every commit
* **Objective:** Look for compilation errors
* **Generates:** `mpanel-VERSION-linux-x86_64`, `mpanel-VERSION-windows-x86_64.exe`, and `mpanel-VERSION-linux_debian-amd64.deb`

## Publish Release
Location: `.github/workflows/release.yml`
* **Runs:** When new tag is created (starting with v*)
* **Objective:** Create Github Release draft and Attach Binaries
* **Generates:** Release Draft with Pre-Generated Changelog, with `mpanel-VERSION-linux-x86_64`, `mpanel-VERSION-windows-x86_64.exe`, and `mpanel-VERSION-linux_debian-amd64.deb` attached.

The workflow also updates the `apt/` folder in `Pratschi/mpanel.github.io` on
the `main` branch. It creates that branch if the website repository is empty,
and seeds `apt/` from `.github/pages/apt` on the first update. Later releases
change only `apt/`, preserving the rest of the website repository.

### Required secrets
* `APT_SIGNING_KEY`: the private GPG key used to sign the APT repository.
* `MPANEL_WEBSITE_TOKEN`: a  access token with access to `Pratschi/mpanel.github.io` with **Read and Write Permissions.**

To create `MPANEL_WEBSITE_TOKEN`, go to
[GitHub fine-grained personal access tokens](https://github.com/settings/personal-access-tokens/new),
select `Pratschi/mpanel.github.io` as its only repository, and grant
**Contents: Read and write**. Then, in `Pratschi/MPanel`, open
**Settings → Secrets and variables → Actions → New repository secret**; enter
`MPANEL_WEBSITE_TOKEN` as the name and paste the token as its value.