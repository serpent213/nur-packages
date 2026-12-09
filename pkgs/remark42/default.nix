# Thin wrapper around nixpkgs' remark42 (1.18+ since NixOS 26.11), so version
# and hashes come from nixpkgs. Adds what our module relies on: custom CSS
# baked into the embedded frontend, the backup/restore/import scripts and an
# unpacked copy of the frontend in $out/public.
#
# No {% REMARK_URL %} substitution any more: since 1.18 the server fills in the
# placeholder as it serves the files.
{
  lib,
  remark42,
  writeText,
  customCSS ? null,
}:
remark42.overrideAttrs (old: {
  preBuild =
    (old.preBuild or "")
    + lib.optionalString (customCSS != null) ''
      chmod -R u+w app/cmd/web
      cat ${writeText "remark42-custom.css" customCSS} >> app/cmd/web/remark.css
    ''
    + ''
      mkdir -p $out/public
      cp -R app/cmd/web/. $out/public/
    '';

  postInstall =
    (old.postInstall or "")
    + ''
      install -Dm755 ${old.src}/backend/scripts/backup.sh $out/bin/backup
      install -Dm755 ${old.src}/backend/scripts/restore.sh $out/bin/restore
      install -Dm755 ${old.src}/backend/scripts/import.sh $out/bin/import
    '';
})
