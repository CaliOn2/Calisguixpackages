(define-module (b4fetch_pkg)
  #:use-module (guix packages)
  #:use-module (guix git-download)
  #:use-module (guix derivations)
  #:use-module (guix build-system trivial)
  #:use-module (guix licenses)
  #:use-module (guix gexp)
  #:use-module (guix build utils)
  #:use-module (gnu packages curl)
  #:use-module (gnu packages package-management)
  #:use-module (gnu packages build-tools)
  #:use-module (gnu packages base)
  #:use-module (gnu packages bash)
  #:use-module (gnu packages file-systems)
)

(define-public b4fetch
  (package
    (name "4fetch")
    (version "9e696d3e") ;Do not fuck with this
    (source
      (origin
        (method git-fetch)
	(uri
	  (git-reference
	    (url "https://github.com/CaliOn2/4fetch")
            (commit "9e696d3efd21e995a892e332029671fd4a9e5ece")
	  )
	)
	(file-name (git-file-name name version))
	(sha256
	  (base32
	    "1fkybsdn40jr8drlhv1yylyndrra9912b9ckxqdgb0sv6l12vb1j" ;Do not fuck with this
	  )
	)
      )
    )
    (build-system trivial-build-system)
    (arguments
      `(
       #:modules ((guix build utils))
       #:builder
         (begin
            (use-modules (guix build utils))
            (let* 
              (
                (out (assoc-ref %outputs "out"))
                (source (assoc-ref %build-inputs "source"))
                (bin (string-append out "/bin"))
                (lib (string-append out "/lib"))
              )

              (setenv "PATH"
                (string-append
                  (assoc-ref %build-inputs "bash") "/bin" ":"
                  (assoc-ref %build-inputs "coreutils") "/bin" ":"
                  (assoc-ref %build-inputs "bindfs") "/bin" ":"
                  (getenv "PATH")
                )
              )
              (mkdir out)
              (mkdir lib)
              (copy-recursively source lib)

              ;; this needs to be done else prefilter and filter eat eachother
              (substitute* (string-append lib "/4fetch.sh")
                (
                  ("prefilter.sed")
                  "pooflooter.sed"
                )
              )

              (map
                  (lambda file
                    (substitute* (string-append lib "/4fetch.sh")
                      ( 
                        ((car file))
                        (string-append lib "/" (car file))
                      )
                    ) 
                  ) 
                  (list
                    "boards.awk"
                    "comments.awk"
                    "pooflooter.sed"
                    "filter.sed"
                    "threads.awk"
                  ) 
              )
              
              (substitute* (string-append lib "/4fetch.sh")
                (
                  ("pooflooter.sed")
                  "prefilter.sed"
                )
              )
 
              (invoke "chmod" "-R" "-w+x" lib)
 
              (mkdir bin)

              (symlink
                (string-append lib "/4fetch.sh")
                (string-append bin "/4fetch")
              )
            )
         )
      )
    )   
    (native-inputs
      `(
        ("bash", bash)
        ("coreutils", coreutils)
        ("bindfs", bindfs)
      )
    )
    (propagated-inputs
      `(
        ("curl", curl)
        ("sed", sed)
        ("bash", bash)
        ("coreutils", coreutils)
      )
    )
    (synopsis "DO NOT INSTALL!")
    (description
      "A slop trough for good little piggies"
    )
    (home-page "https://4chan.org")
    (license unlicense)
    (supported-systems '("x86_64-linux"))
  )
)