;;; iceberg-theme-test.el --- Offline Iceberg theme checks -*- lexical-binding: t; -*-

;;; Commentary:
;;
;; Exercise the public theme loader and check face specs without installing
;; optional packages or needing an interactive display.
;;
;;; Code:

(require 'ert)

(declare-function ansi-color-apply "ansi-color" (string))

(defconst iceberg-test--theme-directory
  (file-name-directory
   (directory-file-name (file-name-directory load-file-name)))
  "Directory containing the theme under test.")

(defmacro iceberg-test--with-theme (&rest body)
  "Load Iceberg with the public theme loader and run BODY."
  (declare (indent 0) (debug t))
  `(let ((custom-theme-load-path (list iceberg-test--theme-directory)))
     (unwind-protect
         (progn
           (load-theme 'iceberg t)
           ,@body)
       (when (custom-theme-enabled-p 'iceberg)
         (disable-theme 'iceberg)))))

(defun iceberg-test--attributes (face)
  "Return the Iceberg attributes for FACE on this display."
  (let ((setting (assq 'iceberg (get face 'theme-face))))
    (should setting)
    (face-spec-choose (cadr setting))))

(ert-deftest iceberg-test-load-and-toggle ()
  (iceberg-test--with-theme
    (should (featurep 'iceberg-theme))
    (should (custom-theme-enabled-p 'iceberg))
    (should (equal (plist-get (iceberg-test--attributes 'default) :background)
                   "#161822"))
    (disable-theme 'iceberg)
    (should-not (custom-theme-enabled-p 'iceberg))
    (enable-theme 'iceberg)
    (should (custom-theme-enabled-p 'iceberg))))

(ert-deftest iceberg-test-face-spec-shape ()
  (iceberg-test--with-theme
    (let ((seen (make-hash-table :test 'eq)))
      (dolist (setting (get 'iceberg 'theme-settings))
        (when (eq (car setting) 'theme-face)
          (let ((face (nth 1 setting)))
            (ert-info ((format "Face: %s" face))
              (should-not (gethash face seen))
              (puthash face t seen)
              (dolist (clause (nth 3 setting))
                (should (= 2 (length clause)))
                (let ((attributes (cadr clause)))
                  (should (consp attributes))
                  (while attributes
                    (should (keywordp (car attributes)))
                    (should (consp (cdr attributes)))
                    (setq attributes (cddr attributes))))))))))))

(ert-deftest iceberg-test-built-in-face-regressions ()
  (iceberg-test--with-theme
    (require 'dired)
    (should (equal (face-foreground 'dired-flagged nil 'default) "#E27878"))
    (require 'diff-mode)
    (require 'ido)
    (dolist (face '(ido-first-match dired-flagged diff-refine-changed))
      (should (facep face)))
    (should (equal (iceberg-test--attributes 'ido-first-match)
                   '(:foreground "#84A0C6" :weight bold)))
    (should (eq (plist-get (iceberg-test--attributes 'diff-refine-changed)
                           :inherit)
                'diff-changed))
    (should (equal (iceberg-test--attributes 'font-lock-comment-delimiter-face)
                   (iceberg-test--attributes 'font-lock-comment-face)))))

(ert-deftest iceberg-test-optional-package-face-regressions ()
  (iceberg-test--with-theme
    (should (equal (iceberg-test--attributes 'company-tooltip-annotation)
                   '(:foreground "#A093C7")))
    (should (equal (iceberg-test--attributes 'imenu-list-entry-face-2)
                   '(:foreground "#89B8C2")))
    (should (equal (iceberg-test--attributes 'company-preview)
                   '(:background "#282D43" :foreground "#C7C9D1")))))

(ert-deftest iceberg-test-completions-use-iceberg-accents ()
  (iceberg-test--with-theme
    (should (equal (plist-get (iceberg-test--attributes 'completions-common-part)
                              :foreground)
                   "#84A0C6"))
    (should (equal (plist-get (iceberg-test--attributes 'completions-first-difference)
                              :foreground)
                   "#E2A478"))
    (should (equal (plist-get (iceberg-test--attributes 'completions-annotations)
                              :foreground)
                   "#9DA5B4"))
    (should (equal (plist-get (iceberg-test--attributes 'completions-highlight)
                              :background)
                   "#454D73"))))

(ert-deftest iceberg-test-inline-completion-faces ()
  (iceberg-test--with-theme
    (skip-unless (require 'completion-preview nil t))
    (dolist (face '(completion-preview completion-preview-exact
                    completion-preview-highlight))
      (should (facep face))
      (should (iceberg-test--attributes face)))
    (should (equal (plist-get (iceberg-test--attributes 'completion-preview-exact)
                              :foreground)
                   "#89B8C2"))))

(ert-deftest iceberg-test-ansi-normal-and-bright-colors ()
  (iceberg-test--with-theme
    (require 'ansi-color)
    (skip-unless (facep 'ansi-color-black))
    (let ((normal '("#161822" "#E27878" "#B4BE82" "#E2A478"
                    "#84A0C6" "#A093C7" "#89B8C2" "#C7C9D1"))
          (bright '("#8086A6" "#E98989" "#C0CA8E" "#E9B189"
                    "#91ACD1" "#ADA0D3" "#95C4CE" "#D6D8E1")))
      (dolist (case `((30 :foreground ,normal) (40 :background ,normal)
                      (90 :foreground ,bright) (100 :background ,bright)))
        (let ((code (car case))
              (attribute (cadr case)))
          (dolist (color (nth 2 case))
            (ert-info ((format "ANSI SGR code: %d" code))
              (let ((styled (ansi-color-apply (format "\e[%dmx\e[0my" code))))
                (should (equal (substring-no-properties styled) "xy"))
                (should (equal (plist-get (get-text-property 0 'font-lock-face styled)
                                          attribute)
                               color))
                (should-not (get-text-property 1 'font-lock-face styled))))
            (setq code (1+ code))))))))

;;; iceberg-theme-test.el ends here
