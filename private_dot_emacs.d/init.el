;;; init.el --- Personal Emacs configuration -*- lexical-binding: t; -*-

;;; Commentary:
;; Minimal Catppuccin Mocha-themed Emacs setup with Evil and Eshell.

;;; Code:

;; Keep generated Custom state out of this managed init file.
(setq custom-file (locate-user-emacs-file "custom.el"))
(when (file-readable-p custom-file)
  (load custom-file nil 'nomessage))

;; Keep backups and auto-save files in one directory instead of beside the
;; files being edited.
(defvar my-emacs-backup-directory
  (expand-file-name "backups/" user-emacs-directory))
(make-directory my-emacs-backup-directory t)
(setq backup-directory-alist
      `(("." . ,my-emacs-backup-directory))
      auto-save-file-name-transforms
      `((".*" ,my-emacs-backup-directory t)))

;; Keep Emacs focused on the buffer by hiding the traditional chrome.
(menu-bar-mode -1)
(tool-bar-mode -1)
(scroll-bar-mode -1)
(setq inhibit-startup-screen t
      inhibit-startup-message t
      visible-bell t)

;; Vim-style relative line numbers: the current line is absolute, while
;; surrounding lines show their distance from it.
(setq display-line-numbers-type 'relative)
(global-display-line-numbers-mode 1)

;; Load the shared Catppuccin Mocha theme from ~/.emacs.d/themes.
(add-to-list 'custom-theme-load-path
             (expand-file-name "themes" user-emacs-directory))
(load-theme 'catppuccin-mocha t)

;; Increase the default text size from Emacs's 10-point default to 12 points.
(set-face-attribute 'default nil :family "Monaspace Neon NF" :height 120)
(set-face-attribute 'fixed-pitch nil :family "Monaspace Neon NF")
(set-face-attribute 'variable-pitch nil :family "Monaspace Neon NF")

;; Install Evil, Markdown, CSV, which-key, and Treemacs from GNU, NonGNU,
;; and MELPA
;; when they are not available.
(require 'package)
(setq package-archives
      '(("gnu" . "https://elpa.gnu.org/packages/")
        ("nongnu" . "https://elpa.nongnu.org/nongnu/")
        ("melpa" . "https://melpa.org/packages/"))
      package-archive-priorities '(("gnu" . 10) ("nongnu" . 5) ("melpa" . 5))
      package-pinned-packages '((evil . "nongnu"))
      package-selected-packages
      '(evil markdown-mode csv-mode which-key treemacs))
(package-initialize)

(dolist (package '(evil markdown-mode csv-mode which-key treemacs))
  (unless (package-installed-p package)
    (condition-case err
        (progn
          (unless (assq package package-archive-contents)
            (package-refresh-contents))
          (package-install package))
      (error
       (message "Could not install %s: %s"
                package (error-message-string err))))))

(declare-function evil-mode "evil" (&optional arg))
(when (require 'evil nil t)
  (evil-mode 1))

;; Show available keybindings after entering a prefix key.
(when (require 'which-key nil t)
  (which-key-mode 1))

;; Tree-style project file browser (toggle with C-c t or F8).
(global-set-key (kbd "C-c t") #'treemacs)
(global-set-key (kbd "<f8>") #'treemacs)

(with-eval-after-load 'treemacs
  (setq treemacs-width 32
        treemacs-position 'left
        treemacs-is-never-other-window t
        treemacs-follow-after-init t)
  (treemacs-follow-mode t)
  (treemacs-filewatch-mode t)

  ;; Keep tree navigation comfortable when using Evil.
  (with-eval-after-load 'evil
    (evil-define-key 'normal treemacs-mode-map
      (kbd "h") #'treemacs-collapse-parent-node
      (kbd "j") #'treemacs-next-line
      (kbd "k") #'treemacs-previous-line
      (kbd "l") #'treemacs-TAB-action
      (kbd "RET") #'treemacs-RET-action
      (kbd "q") #'treemacs-quit)))

;; Edit Markdown files with syntax highlighting and Markdown commands.
(when (require 'markdown-mode nil t)
  (add-to-list 'auto-mode-alist
               '("\\.\\(?:md\\|markdown\\)\\'" . markdown-mode)))

;; Better CSV/TSV editing: detect separators, align columns on screen, and
;; keep the first row visible as a header while scrolling.
(defun my-csv-mode-setup ()
  "Set up a CSV or TSV buffer for interactive editing."
  (csv-guess-set-separator)
  (csv-align-mode 1)
  (csv-header-line))

(when (require 'csv-mode nil t)
  (setq csv-align-style 'auto
        csv-align-padding 2
        csv-align-max-width 50)
  (add-hook 'csv-mode-hook #'my-csv-mode-setup)
  (add-to-list 'auto-mode-alist '("\\.[Cc][Ss][Vv]\\'" . csv-mode))
  (add-to-list 'auto-mode-alist '("\\.[Tt][Ss][Vv]\\'" . tsv-mode))

  ;; Commands not included in csv-mode's default C-c prefix map.
  (define-key csv-mode-map (kbd "C-c C-g") #'csv-guess-set-separator)
  (define-key csv-mode-map (kbd "C-c C-h") #'csv-header-line)
  (define-key csv-mode-map (kbd "C-c C-i") #'csv-insert-column)

  (with-eval-after-load 'evil
    (evil-define-key 'normal csv-mode-map
      (kbd "TAB") #'csv-tab-command
      (kbd "S-TAB") #'csv-backtab-command
      (kbd "C-c C-g") #'csv-guess-set-separator
      (kbd "C-c C-h") #'csv-header-line
      (kbd "C-c C-i") #'csv-insert-column)))

;; Built-in Eshell with persistent, deduplicated history.
(defvar eshell-history-size)
(defvar eshell-hist-ignoredups)
(defvar eshell-save-history-on-exit)
(defvar eshell-buffer-maximum-lines)
(defvar eshell-scroll-to-bottom-on-input)
(declare-function eshell-truncate-buffer "esh-mode" ())

(global-set-key (kbd "C-c e") #'eshell)

(with-eval-after-load 'em-hist
  (setq eshell-history-size 10000
        eshell-hist-ignoredups t
        eshell-save-history-on-exit t))

(with-eval-after-load 'esh-mode
  (setq eshell-buffer-maximum-lines 10000
        eshell-scroll-to-bottom-on-input 'this)
  (add-hook 'eshell-output-filter-functions #'eshell-truncate-buffer))

;; Yazi-like Dired: hjkl navigation, Space selection, and staged copy/cut/paste.
(defvar my-dired-clipboard nil
  "Files staged for the next Dired paste.")
(defvar my-dired-clipboard-action 'copy
  "Action to perform when pasting `my-dired-clipboard'.")

(defun my-dired-toggle-mark ()
  "Toggle the mark at point without moving point."
  (interactive)
  (when (dired-get-filename nil t)
    (let ((position (point)))
      (if (eq (char-after (line-beginning-position)) dired-marker-char)
          (dired-unmark 1)
        (dired-mark 1))
      (goto-char position))))

(defun my-dired-yank ()
  "Stage marked files for copying."
  (interactive)
  (setq my-dired-clipboard (dired-get-marked-files)
        my-dired-clipboard-action 'copy)
  (message "Yanked %d item%s for copying"
           (length my-dired-clipboard)
           (if (= (length my-dired-clipboard) 1) "" "s")))

(defun my-dired-cut ()
  "Stage marked files for moving."
  (interactive)
  (setq my-dired-clipboard (dired-get-marked-files)
        my-dired-clipboard-action 'move)
  (message "Cut %d item%s for moving"
           (length my-dired-clipboard)
           (if (= (length my-dired-clipboard) 1) "" "s")))

(defun my-dired-paste ()
  "Paste the staged files into the current Dired directory."
  (interactive)
  (unless my-dired-clipboard
    (user-error "Dired clipboard is empty"))
  (let* ((target (dired-current-directory))
         (files my-dired-clipboard)
         (moving (eq my-dired-clipboard-action 'move))
         (name-constructor
          (lambda (old-name)
            (expand-file-name
             (file-name-nondirectory (directory-file-name old-name))
             target))))
    (dired-create-files
     (if moving #'rename-file #'dired-copy-file)
     (if moving "Move" "Copy")
     files name-constructor (if moving ?M ?C))
    (when moving
      (setq my-dired-clipboard nil))
    (message "%s %d item%s into %s"
             (if moving "Moved" "Pasted")
             (length files)
             (if (= (length files) 1) "" "s")
             target)))

(with-eval-after-load 'dired
  (require 'dired-aux)

  ;; Navigation.
  (define-key dired-mode-map (kbd "h") #'dired-up-directory)
  (define-key dired-mode-map (kbd "j") #'dired-next-line)
  (define-key dired-mode-map (kbd "k") #'dired-previous-line)
  (define-key dired-mode-map (kbd "l") #'dired-find-file)

  ;; Selection and file operations.
  (define-key dired-mode-map (kbd "SPC") #'my-dired-toggle-mark)
  (define-key dired-mode-map (kbd "u") #'dired-unmark)
  (define-key dired-mode-map (kbd "a") #'dired-create-directory)
  (define-key dired-mode-map (kbd "r") #'dired-do-rename)
  (define-key dired-mode-map (kbd "d") #'dired-flag-file-deletion)
  (define-key dired-mode-map (kbd "D") #'dired-do-flagged-delete)
  (define-key dired-mode-map (kbd "y") #'my-dired-yank)
  (define-key dired-mode-map (kbd "x") #'my-dired-cut)
  (define-key dired-mode-map (kbd "p") #'my-dired-paste)

  ;; gg goes to the top, G to the bottom, and gr refreshes.
  (define-prefix-command 'my-dired-g-map)
  (define-key dired-mode-map (kbd "g") #'my-dired-g-map)
  (define-key my-dired-g-map (kbd "g") #'beginning-of-buffer)
  (define-key my-dired-g-map (kbd "r") #'revert-buffer)
  (define-key dired-mode-map (kbd "G") #'end-of-buffer)

  ;; Make the same bindings active in Evil's normal state.
  (with-eval-after-load 'evil
    (evil-define-key 'normal dired-mode-map
      (kbd "h") #'dired-up-directory
      (kbd "j") #'dired-next-line
      (kbd "k") #'dired-previous-line
      (kbd "l") #'dired-find-file
      (kbd "SPC") #'my-dired-toggle-mark
      (kbd "u") #'dired-unmark
      (kbd "a") #'dired-create-directory
      (kbd "r") #'dired-do-rename
      (kbd "d") #'dired-flag-file-deletion
      (kbd "D") #'dired-do-flagged-delete
      (kbd "y") #'my-dired-yank
      (kbd "x") #'my-dired-cut
      (kbd "p") #'my-dired-paste
      (kbd "g g") #'beginning-of-buffer
      (kbd "g r") #'revert-buffer
      (kbd "G") #'end-of-buffer)))

;;; init.el ends here
