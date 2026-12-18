# Review thread images

Treat images in review threads as primary evidence: download them into
`/tmp/review-images/<thread-id>/` and open them with `ReadMediaFile`. Read the
image itself to learn which files, controls, or lines the reviewer means.

## Finding image references

Check every note body in the thread, not only the first:

- Markdown: `![alt](url)` (GitLab may append `{width=… height=…}`)
- HTML: `<img … src="url">`
- GitLab project uploads: `/uploads/<hash>/<filename>`
- GitHub attachments: `https://github.com/user-attachments/assets/…` or
  `https://private-user-images.githubusercontent.com/…`

## Downloading

```bash
mkdir -p /tmp/review-images/<thread-id>
```

After downloading, run `file <path>` to confirm it is an image rather than an
HTML sign-in page.

### GitLab (`glab`)

For project-relative `/uploads/<hash>/<filename>`, use the API path — the web
URL can return an HTML sign-in page even with a token header:

```bash
glab api "projects/:id/uploads/<hash>/<filename>" \
  > /tmp/review-images/<thread-id>/<filename>
```

For full image URLs on a GitLab host:

```bash
curl -sfL -H "PRIVATE-TOKEN: $(glab config get token --host <gitlab-host>)" \
  "<image-url>" -o /tmp/review-images/<thread-id>/<filename>
```

### GitHub (`gh`)

Public attachment URLs download directly; for private repositories, pass the
token:

```bash
curl -sfL -H "Authorization: Bearer $(gh auth token)" \
  "<image-url>" -o /tmp/review-images/<thread-id>/<filename>
```

If an image cannot be fetched (expired link, missing permission), report the
failed URL and why in the thread summary so the user can supply it.
