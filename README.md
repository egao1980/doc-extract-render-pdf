# doc-extract-render-pdf

`:pdf` methods for [`doc-extract-render`](https://github.com/egao1980/doc-extract-render). Own repo — canned publish forces `provides=(system)`, so a slash system never lands on GHCR.

```lisp
(asdf:load-system "doc-extract-render-pdf")

(let ((browser (stack-browser:make-mock-browser-backend
                :pdf (make-array 5 :element-type '(unsigned-byte 8)
                                 :initial-contents '(37 80 68 70 45)))))
  (stack-doc-extract-render:render-document doc :pdf :browser browser))
```

| GF | Behavior |
|----|----------|
| `render-document` `:pdf` | render `:html` → `browser-protocol:print-pdf` (pass `:browser` or bind `*browser-backend*`) |
| `parse-document` `:pdf` | `find-extractor :pdf` then `extract-document` — no new parser |

Default CI uses a mock browser (canned PDF bytes) and a mock extractor. Live Chrome / pdfium is not required.

## License

MIT — see [LICENSE](LICENSE).
