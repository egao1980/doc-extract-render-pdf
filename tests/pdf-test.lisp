(in-package #:doc-extract-render-pdf/tests)

(defparameter +canned-pdf+
  (make-array 8 :element-type '(unsigned-byte 8)
              :initial-contents '(37 80 68 70 45 49 46 52)))

(defun %tiny-doc ()
  (doc-extract-protocol:ensure-ids
   (doc-extract-protocol:make-extracted-document
    :blocks
    (list (doc-extract-protocol:make-section-block
           :title "PDF" :level 1
           :children
           (list (doc-extract-protocol:make-text-block
                  :text "Hello from HTML.")))))))

(defclass mock-pdf-extractor (doc-extract-protocol:doc-extract-backend)
  ((document :initarg :document :accessor mock-pdf-document)))

(defmethod doc-extract-protocol:extract-document
    ((backend mock-pdf-extractor) source &key format)
  (declare (ignore source format))
  (mock-pdf-document backend))

(deftest render-pdf-uses-mock-browser
  (let* ((doc (%tiny-doc))
         (browser (browser-protocol:make-mock-browser-backend :pdf +canned-pdf+))
         (out (doc-extract-render:render-document doc :pdf :browser browser)))
    (ok (equalp +canned-pdf+ out))
    (ok (search "data:text/html" (browser-protocol:mock-browser-url browser)))))

(deftest render-pdf-uses-star-backend
  (let* ((doc (%tiny-doc))
         (browser (browser-protocol:make-mock-browser-backend :pdf +canned-pdf+))
         (browser-protocol:*browser-backend* browser)
         (out (doc-extract-render:render-document doc :pdf)))
    (ok (equalp +canned-pdf+ out))))

(deftest render-pdf-to-stream
  (let* ((doc (%tiny-doc))
         (browser (browser-protocol:make-mock-browser-backend :pdf +canned-pdf+))
         (sink (make-broadcast-stream)))
    (ok (streamp (doc-extract-render:render-document
                  doc :pdf :browser browser :stream sink)))))

(deftest parse-pdf-uses-mock-extractor
  (let* ((expected (%tiny-doc))
         (backend (make-instance 'mock-pdf-extractor :document expected))
         (doc-extract-protocol:*extractors* nil))
    (doc-extract-protocol:register-extractor backend
                                             :formats '(:pdf)
                                             :priority 100)
    (let ((got (doc-extract-render:parse-document #(1 2 3) :pdf)))
      (ok (eq expected got)))))

(deftest parse-pdf-no-extractor-signals
  (let ((doc-extract-protocol:*extractors* nil))
    (ok (signals (doc-extract-render:parse-document #(37 80) :pdf)
                 'doc-extract-protocol:no-extractor-for-format))))

(deftest parse-pdf-use-backend
  (let* ((expected (%tiny-doc))
         (backend (make-instance 'mock-pdf-extractor :document expected))
         (doc-extract-protocol:*extractors* nil))
    (ok (eq expected
            (handler-bind
                ((doc-extract-protocol:no-extractor-for-format
                  (lambda (c)
                    (declare (ignore c))
                    (invoke-restart 'doc-extract-protocol:use-backend backend))))
              (doc-extract-render:parse-document #(1) :pdf))))))

(deftest pdf-text-fidelity-live
  (skip "live pdfium / Chrome not required in default CI"))
