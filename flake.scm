;; The goonix development and CI shells of Pandora's Forum, beside flake.nix.
;;
;;   guix shell .       Rust 1.97.0 with wasm32 support and the project tools
;;   guix shell .#ci    also cargo-fuzz, its nightly, and Playwright's browsers
;;
;; The rust-toolchain.toml pin matches CI.  rust-toolchain-proxies provides
;; the cargo/rustc/rustup selection the Nix shell gets from rustup without
;; downloading or linking toolchains into $HOME.  The project's pinned pnpm,
;; wasm-bindgen-cli, Node 22 and Playwright browsers come from the toolchains
;; library; goat, binaryen and cargo-nextest are the packages specific to
;; this project.
;;
;; The Nix .envrc remains unchanged.  Enter this environment with guix shell
;; until goonix's direnv integration is available.
(flake
 (format 1)
 (description "Development and CI environment for Pandora's Forum")
 (modules "guix")
 (inputs
  (toolchains (local "../goonix-toolchains")
              (commit "d3ba1ff867ab56025e88125577f01110e4e50f73")
              (as library)))
 (outputs
  (lambda (in)
    (use-modules (toolchains rust)
                 (toolchains rust tools)
                 (toolchains node)
                 (toolchains pnpm)
                 (toolchains playwright)
                 (gnu packages base)
                 (gnu packages check)
                 (gnu packages commencement)
                 (gnu packages llvm)
                 (gnu packages pkg-config)
                 (gnu packages version-control)
                 ((gnu packages web) #:select (jq))
                 (pandoras-forum packages))

    (define stable
      (rust-toolchain-from-file
       (self-file in "rust-toolchain.toml")
       ;; rust-src serves rust-analyzer and the source views of the tools.
       #:components '("rust-src")))
    (define nightly
      (rust-toolchain "nightly-2026-10-22" #:profile 'minimal))
    (define rust-proxies
      (rust-toolchain-proxies
       stable `(("nightly-2026-10-22" . ,nightly))))
    (define node (node-toolchain "22"))
    (define pnpm (pnpm-package "10.28.0" #:node node))
    (define bindgen (wasm-bindgen-cli "0.2.129"))
    (define deny (cargo-deny))
    (define nextest (@@ (pandoras-forum packages) cargo-nextest))
    (define fuzz (cargo-fuzz))
    (define browsers
      ;; The CI shell's Chromium, its headless shell, and FFmpeg, at the
      ;; revisions @playwright/test 1.56.1 requests.  The package's native
      ;; search path sets PLAYWRIGHT_BROWSERS_PATH to share/ms-playwright.
      (playwright-browsers "1.56.1"))

    ;; gcc-toolchain is the C compiler for bundled C dependencies, as the
    ;; Nix shell's gcc stdenv is.  Clang and lld are additional tools for
    ;; cargo-fuzz; neither is a second C compiler toolchain in the profile.
    (define common
      (list rust-proxies
            goat bindgen pnpm node binaryen deny nextest
            pkg-config clang lld git jq gcc-toolchain))
    (define ci-extra (list fuzz browsers))

    `((shells
       (default
        . ,(shell
            (packages common)
            (environment
             '(("PLAYWRIGHT_SKIP_BROWSER_DOWNLOAD" . "1")
               ("COREPACK_ENABLE_STRICT" . "0")))))
       (ci
        . ,(shell
            (packages (append common ci-extra))
            (environment
             '(("PLAYWRIGHT_SKIP_BROWSER_DOWNLOAD" . "1")
               ("COREPACK_ENABLE_STRICT" . "0")
               ("PANDORAS_FORUM_FUZZ_TOOLCHAIN" . "nightly-2026-10-22"))))))
      (packages
       (default . ,stable)
       (rust-toolchain . ,stable)
       (rust-nightly . ,nightly)
       (rust-toolchain-proxies . ,rust-proxies)
       (goat . ,goat)
       (wasm-bindgen-cli . ,bindgen)
       (pnpm . ,pnpm)
       (cargo-deny . ,deny)
       (cargo-fuzz . ,fuzz)
       (binaryen . ,binaryen)
       (cargo-nextest . ,nextest)
       (playwright-browsers . ,browsers))))))
