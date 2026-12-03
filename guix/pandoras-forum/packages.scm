;;; Packages specific to Pandora's Forum's development shells.

(define-module (pandoras-forum packages)
  #:use-module (toolchains binary)
  #:use-module (guix packages)
  #:use-module (guix download)
  #:use-module (guix gexp)
  #:use-module ((guix licenses) #:prefix license:)
  #:use-module ((gnu packages check) #:select ((cargo-nextest . goonix-cargo-nextest)))
  #:use-module ((guix utils) #:select (%current-system))
  #:export (goat binaryen cargo-nextest))

;; goat lints the AT Protocol lexicons (cargo xtask lex lint, and the CI
;; lexicons job).  Go 1.27 is required to build v0.2.6; upstream publishes
;; this static release executable, so the shell does not need a Go compiler
;; or a second copy of goat's module dependencies.  The release checksums
;; file covers both archives.
(define goat
  (binary-package
   #:name "goat"
   #:version "0.2.6"
   #:sources
   (lambda (system)
     (list
      (origin
        (method url-fetch)
        (uri (string-append
              "https://github.com/bluesky-social/goat/releases/download/v0.2.6/"
              (if (string=? system "aarch64-linux")
                  "goat_Linux_arm64.tar.gz"
                  "goat_Linux_x86_64.tar.gz")))
        (sha256
         (base32
          (if (string=? system "aarch64-linux")
              "1md8jk2pf5hdd22q4sx8j76y333rj1aglfhfffybk9kvf7xvxd7a"
              "0xk2ks60h4simxrsnjv67m8kv4d0f2n6gx6sm05rxalcvlzyscp1"))))))
   #:install
   #~(lambda (roots outputs)
       (let ((out (assoc-ref outputs "out")))
         (install-file (string-append (car roots) "/goat")
                       (string-append out "/bin"))
         (for-each
          (lambda (file)
            (install-file (string-append (car roots) "/" file)
                          (string-append out "/share/doc/goat")))
          '("README.md" "CHANGELOG.md" "LICENSE-APACHE" "LICENSE-DUAL"
            "LICENSE-MIT"))))
   #:supported-systems '("x86_64-linux" "aarch64-linux")
   #:synopsis "AT Protocol command-line tool and lexicon linter"
   #:description "goat validates AT Protocol lexicons and provides commands
for repositories, identities, records and the network.  This package carries
upstream's statically linked Linux release executable."
   #:home-page "https://github.com/bluesky-social/goat"
   #:license (list license:asl2.0 license:expat)))

;; Upstream's release binary is newer than goonix's binaryen 125.  The
;; project calls wasm-opt for the engine's production size check; do not
;; substitute an older optimizer for that purpose.
(define binaryen
  (binary-package
   #:name "binaryen"
   #:version "133"
   #:sources
   (lambda (system)
     (list
      (origin
        (method url-fetch)
        (uri (string-append
              "https://github.com/WebAssembly/binaryen/releases/download/"
              "version_133/binaryen-version_133-"
              (if (string=? system "aarch64-linux") "aarch64" "x86_64")
              "-linux.tar.gz"))
        (sha256
         (base32
          (if (string=? system "aarch64-linux")
              "1y4v55zl4g8kirb5n9jz30b6fx910znahv7kxkxx0f5gdyjpxh49"
              "12bllf17fyglg8lk5f5vfwk3xk1g49w4pbbfv69xnxak7y0wgj9d"))))))
   #:supported-systems '("x86_64-linux" "aarch64-linux")
   #:synopsis "WebAssembly optimizer and toolchain"
   #:description "Binaryen's wasm-opt and related WebAssembly tools, from
upstream's statically linked release distribution."
   #:home-page "https://github.com/WebAssembly/binaryen"
   #:license license:asl2.0))

;; nextest runs the workspace's test processes.  Use upstream's current
;; statically linked release rather than the older goonix source package;
;; the project's own CI configuration has no custom nextest profile.
(define cargo-nextest
  (binary-package
   #:name "cargo-nextest"
   #:version "0.9.152"
   #:sources
   (lambda (system)
     (list
      (origin
        (method url-fetch)
        (uri (string-append
              "https://github.com/nextest-rs/nextest/releases/download/"
              "cargo-nextest-0.9.152/cargo-nextest-0.9.152-"
              (if (string=? system "aarch64-linux") "aarch64" "x86_64")
              "-unknown-linux-musl.tar.gz"))
        (sha256
         (base32
          (if (string=? system "aarch64-linux")
              "15bhsz48l2rvzldlnp1z6yhr1b1x1wk9q3gighj4nflwkkzdns7i"
              "0w8g9bhyg91ay9rzq4kzjwkspj58hsfksh481afycznh1rwmy72j"))))))
   #:install
   #~(lambda (roots outputs)
       (install-file (string-append (car roots) "/cargo-nextest")
                     (string-append (assoc-ref outputs "out") "/bin")))
   #:supported-systems '("x86_64-linux" "aarch64-linux")
   #:home-page "https://nexte.st/"
   #:synopsis "Next-generation Rust test runner"
   #:description "cargo-nextest runs Rust tests in separate processes,
with parallelism, retries and structured reporting.  This is upstream's
statically linked release executable."
   #:license (list license:asl2.0 license:expat)))
