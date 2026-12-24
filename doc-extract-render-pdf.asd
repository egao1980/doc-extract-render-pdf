(defsystem "doc-extract-render-pdf"
  :version "0.1.0"
  :description "PDF render/parse for extracted-document via browser-protocol print-pdf"
  :author "Nikolai Matiushev"
  :license "MIT"
  :depends-on ("doc-extract-render" "browser-protocol")
  :serial t
  :pathname "src"
  :components ((:file "package")
               (:file "pdf"))
  :in-order-to ((test-op (test-op "doc-extract-render-pdf/tests"))))

(defsystem "doc-extract-render-pdf/tests"
  :depends-on ("doc-extract-render-pdf" (:version "rove" "0.15.1") (:version "rove-fixtures" "0.1.2"))
  :pathname "tests"
  :serial t
  :components ((:file "package")
               (:file "pdf-test"))
  :perform (test-op (o c)
             (unless (symbol-call :rove :run c)
               (error "tests failed for ~A" (component-name c)))))
