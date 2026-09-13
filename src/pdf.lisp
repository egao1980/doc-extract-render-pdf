(in-package #:doc-extract-render-pdf)

;;; :pdf render = HTML string → browser-protocol:print-pdf.
;;; parse-document :pdf = find-extractor :pdf (extraction path, no new parser).

(defun html-data-url (html)
  "data: URL for HTML (UTF-8 percent-encoded)."
  (check-type html string)
  (with-output-to-string (out)
    (write-string "data:text/html;charset=utf-8," out)
    (loop for byte across (doc-extract-protocol:utf8-encode html)
          do (if (or (<= 65 byte 90)
                     (<= 97 byte 122)
                     (<= 48 byte 57)
                     (find byte '(45 95 46 126)))
                 (write-char (code-char byte) out)
                 (format out "%~2,'0X" byte)))))

(defun %ensure-browser (browser)
  (or browser
      browser-protocol:*browser-backend*
      (restart-case
          (error 'doc-extract-render:render-error
                 :format :pdf
                 :message "*browser-backend* is nil — bind a backend or pass :browser")
        (use-value (supplied)
          :report "Use a supplied browser backend"
          supplied))))

(defmethod doc-extract-render:render-document
    (doc (format (eql :pdf)) &key stream profile browser &allow-other-keys)
  (let* ((html (doc-extract-render:render-document
                doc :html :profile (or profile :llm)))
         (b (%ensure-browser browser)))
    (browser-protocol:navigate b (html-data-url html))
    (let ((bytes (browser-protocol:print-pdf b)))
      (if stream
          (progn (write-sequence bytes stream) stream)
          bytes))))

(defmethod doc-extract-render:parse-document
    (input (format (eql :pdf)) &key &allow-other-keys)
  (doc-extract-protocol:extract-document
   (doc-extract-protocol:find-extractor :pdf)
   input
   :format :pdf))
