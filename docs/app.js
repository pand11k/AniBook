const releaseApi = "https://api.github.com/repos/pand11k/AniBook/releases?per_page=20";
const releaseFallback = "https://github.com/pand11k/AniBook/releases/tag/v0.4.4";

async function setLatestDownload() {
  const button = document.querySelector("#download-button");
  const versionLabel = document.querySelector("#download-version");

  try {
    const response = await fetch(releaseApi, { headers: { Accept: "application/vnd.github+json" } });
    if (!response.ok) throw new Error("Release list unavailable");
    const releases = await response.json();
    const release = releases.find((item) =>
      item.prerelease && item.assets?.some((asset) => asset.name.toLowerCase().endsWith(".ipa"))
    );
    if (!release) throw new Error("No beta IPA published");

    const ipa = release.assets.find((asset) => asset.name.toLowerCase().endsWith(".ipa"));
    button.href = ipa.browser_download_url;
    versionLabel.textContent = `${release.name.replace(/^anibook\s*/i, "")} · IPA`;
  } catch {
    button.href = releaseFallback;
    versionLabel.textContent = "Последняя beta · IPA";
  }
}

setLatestDownload();
