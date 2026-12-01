;;;; migemo-test.el --- Tests for migemo.el  -*- lexical-binding: t; -*-

;; This file is not part of GNU Emacs.

;; This program is free software; you can redistribute it and/or modify
;; it under the terms of the GNU General Public License as published by
;; the Free Software Foundation, either version 3 of the License, or
;; (at your option) any later version.

;; This program is distributed in the hope that it will be useful,
;; but WITHOUT ANY WARRANTY; without even the implied warranty of
;; MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
;; GNU General Public License for more details.

;; You should have received a copy of the GNU General Public License
;; along with this program.  If not, see <http://www.gnu.org/licenses/>.

;;; Commentary:

;;; Code:

(require 'ert)
(require 'migemo)
(require 'setup-migemo-test)

(defvar migemo-test-str "これは migemo 検索のテストです。")

(ert-deftest migemo-test-roma/kanji ()
  (should (equal 11 (string-match (migemo-search-pattern-get "kensaku") migemo-test-str))))

(ert-deftest migemo-test-eng/kana ()
  (should (equal 14 (string-match (migemo-search-pattern-get "test") migemo-test-str))))

(ert-deftest migemo-test-notfound ()
  (should-not (string-match (migemo-search-pattern-get "tokyo") migemo-test-str)))

(ert-deftest migemo-test-search-fun-dynamic-dispatch ()
  (let* ((isearch-forward nil)
         (isearch-regexp nil)
         (migemo-do-isearch nil)
         (search-fun (isearch-search-fun-migemo)))
    (with-temp-buffer
      (insert "foo1 bar foo2 検索")
      (goto-char (point-min))
      (let ((isearch-forward t))
        (should (funcall search-fun "foo1" (point-max) t)))
      (goto-char (point-min))
      (let ((isearch-forward t)
            (isearch-regexp t))
        (should (funcall search-fun "foo[0-9]" (point-max) t))
        (should (equal (match-string 0) "foo1")))
      (goto-char (point-min))
      (let ((isearch-forward t)
            (migemo-do-isearch t))
        (should (funcall search-fun "kensaku" (point-max) t))
        (should (equal (match-string 0) "検索")))
      (goto-char (point-max))
      (let ((isearch-forward nil))
        (should (funcall search-fun "foo2" (point-min) t))))))

(ert-deftest migemo-test-wdired-replace-search ()
  (require 'dired)
  (require 'wdired)
  (when (boundp 'wdired-search-replace-filenames)
    (let ((dir (make-temp-file "migemo-wdired-" t))
          (isearch-forward nil)
          (isearch-regexp nil))
      (unwind-protect
          (progn
            (write-region "" nil (expand-file-name "foo1.txt" dir))
            (write-region "" nil (expand-file-name "foo2.txt" dir))
            (with-current-buffer (dired-noselect dir)
              (unwind-protect
                  (progn
                    (wdired-change-to-wdired-mode)
                    (goto-char (point-min))
                    (should (replace-search "foo" (point-max) nil nil t nil))
                    (should (equal (match-string 0) "foo"))
                    (goto-char (point-min))
                    (should (replace-search "foo[0-9]" (point-max) t nil t nil))
                    (should (equal (match-string 0) "foo1"))
                    (goto-char (point-max))
                    (should (replace-search "foo" (point-min) nil nil t t))
                    (should (equal (match-string 0) "foo")))
                (kill-buffer (current-buffer)))))
        (delete-directory dir t)))))

;; migemo-test.el ends here
