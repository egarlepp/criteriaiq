// The pictures shipped in the image under attached_assets/, served without
// sign-in (emails, the login and MFA screens and the About page use them).
// Only these folders are public: attached_assets/ also holds the upload
// quarantine, so the folder itself must never be served.
import path from "path";
import express, { type Express } from "express";

const PUBLIC_ASSET_FOLDERS = ["5a_steps", "system/branding"] as const;

export function mountBundledAssets(app: Express, root = path.join(process.cwd(), "attached_assets")): void {
  for (const folder of PUBLIC_ASSET_FOLDERS) {
    app.use(`/attached_assets/${folder}`, express.static(path.join(root, folder), {
      setHeaders: (res) => {
        res.setHeader("Access-Control-Allow-Origin", "*");
        res.setHeader("Access-Control-Allow-Methods", "GET");
        res.setHeader("Access-Control-Allow-Headers", "Content-Type");
        res.setHeader("Cache-Control", "no-cache, no-store, must-revalidate");
        res.setHeader("Pragma", "no-cache");
        res.setHeader("Expires", "0");
      },
      dotfiles: "ignore",
      etag: false,
      fallthrough: true,
      index: false,
      maxAge: 0,
    }));
  }
  app.use("/attached_assets", (_req, res) => {
    res.status(404).json({ message: "File not found" });
  });
}
