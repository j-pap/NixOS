{
  lib,
  stdenvNoCC,
  fetchFromGitHub,
  python3,
  librsvg,
  xcursorgen,
  withHypr ? true,
  withSvg ? false,
  withX11 ? false,
  variant ? "Bibata-Modern-Classic", # Bibata-(Modern/Original)-(Classic/Ice/Amber)[-Right]
}:

assert lib.assertMsg (withHypr || withSvg || withX11)
  "At least one cursor type (withHypr, withSvg, or withX11) must be set to true in order to build this package.";

stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "bibata-hyprcursor";
  version = "1.1.0";

  src = fetchFromGitHub {
    owner = "rtgiskard";
    repo = "bibata_cursor";
    tag = "v${finalAttrs.version}";
    hash = "sha256-Ro/upo5PVzw/fDdEbbKINWyyI+tf/7vdLj/RuS2Q060=";
  };

  postPatch = "patchShebangs ./src/cursor_utils.py";

  nativeBuildInputs = [
    python3
  ]
  ++ lib.optionals withX11 [
    librsvg
    xcursorgen
  ];

  buildPhase = ''
    runHook preBuild

    ./src/cursor_utils.py \
  ''
  + lib.optionalString withHypr "  --hypr \\\n"
  + lib.optionalString withSvg "  --svg \\\n"
  + lib.optionalString withX11 "  --x11 \\\n"
  + ''
      --theme ${variant} \
      --out-dir ./out

    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall

    mkdir -p $out/share/icons
    cp -r ./out/Bibata-* $out/share/icons/

    runHook postInstall
  '';

  meta = {
    description = "Bibata Cursor, with support for svg cursor, hyprcursor and Xcursor";
    homepage = "https://github.com/rtgiskard/bibata_cursor";
    license = lib.licenses.gpl3;
    platforms = lib.platforms.linux;
  };
})
