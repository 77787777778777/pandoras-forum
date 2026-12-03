;;; Packages specific to Pandora's Forum's development shells.

(define-module (pandoras-forum packages)
  #:use-module (toolchains binary)
  #:use-module (guix packages)
  #:use-module (guix download)
  #:use-module (guix gexp)
  #:use-module ((guix licenses) #:prefix license:)
  #:use-module ((guix utils) #:select (%current-system))
  #:export (goat))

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
