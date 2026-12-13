;;; ...  -*- lexical-binding: t -*-
;;; org-jira-links.el --- Minor mode, for translation Jira tasks to
;;                        org-links

;; Copyright (C) 2026 Nesterov Maksim <maxgoonfuture@gmail.com>
;;
;; Author: Nesterov Maksim <maxgoonfuture@gmail.com>
;; Package-Version: 
;; Package-Revision:
;; Keywords : 
;; Homepage: 

;;; Commentary:

;; Minor mode for org-mode to automaticaly translate jira links
;; to org-mode style links

;;; License:

;; This program is free software; you can redistribute it and/or
;; modify it under the terms of the GNU General Public License
;; as published by the Free Software Foundation; either version 2
;; of the License, or (at your option) any later version.

;; This program is distributed in the hope that it will be useful,
;; but WITHOUT ANY WARRANTY; without even the implied warranty of
;; MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
;; GNU General Public License for more details.

;; You should have received a copy of the GNU General Public License
;; along with this program; if not, write to the Free Software
;; Foundation, Inc., 51 Franklin Street, Fifth Floor, Boston, MA
;; 02110-1301, USA.

;;; Commentary:

;; Usage :

;; To enable mode use:
;; M-x org-jira-links-minor-mode

;;; Code:

(defgroup org-jira-links nil
  "Minor mode for auto translation of jira tasks into org-links"
  :link '(url-link "https://github.com/nesterovmaxim31/org-jira-links"))

(defcustom org-jira-links--jira-url "https://jira.com/browse/"
  "Jira links, so every found translate-candidate would be
transformed to URL using this prefix"
  :type '(string)
  :group 'org-jira-links)

(defcustom org-jira-links--translate-candidate-prefix
  (list "TASK-" "ERROR-")
  "Prefix to find translate-candidate"
  :type '(list)
  :group 'org-jira-links)

;; I think it could be to slow to generate regex every time
(defun org-jira-links--generate-regex ()
  "Generate regular expression from variable
`org-jira-links--translate-candidate-prefix'"
  (setq result "")
  (dolist (var org-jira-links--translate-candidate-prefix)
    (if (eq result "")
        (setq result (format "%s[0-9]\\{1,10\\}" var))
      (setq result (concat result
                           (format "\\|%s[0-9]\\{1,10\\}" var)))))
  ;; we add ?: so the first (group) won't set group number for
  ;; (match-beginning) 
  (format "\\(?:^\\|[^[:alnum:][/]\\)\\(%s\\)[[:punct:] ]"
          result))

(defun org-jira-links--locate-translate-candidate (text)
  "In text locate smth like TASK-<number> and return substring start and
end symbol indexs. If nothing is found -> return nil. If found return
 list ('TASK-<number>' , index of first symbol, index of last symbol)"
  ;; We should delete possible space or newline in the start of
  ;; line and punctuation in the end
  (setq result (string-match org-jira-links--regex text))
  (if (eq result nil) nil
    (list (substring text (match-beginning 1) (match-end 1))
          (match-beginning 1) (match-end 1) )))


(defun org-jira-links--translate-links-in-region (start-arg end-arg)
  "Translate all links in current buffer from start to end"
  (save-excursion
    (setq flag t) ;; retval of
    ;; org-jira-links--locate-translate-candidate
    ;; real start and end of region
    (setq start (min start-arg end-arg) end (max start-arg end-arg))
    (setq text (buffer-substring-no-properties start end))
    (setq prev-point 0)
    (goto-char start)

    (while flag
      ;; flag is = ("TASK-... start end")
      (setq flag (org-jira-links--locate-translate-candidate text))
      (if (not (eq flag nil))
          (progn ;; Do replace
            ;; replace-string-in-region works very strange, so
            ;; let's user delete region and then insert
            (goto-char (+ (nth 1 flag) (point)))
            (setq prev-point (point))
            (delete-region (point)
                           (+ (point)
                              (- (nth 2 flag) (nth 1 flag))))
            (insert (format
                     "[[%s%s][%s]]" org-jira-links--jira-url
                     (car flag) (car flag)))
            ;; move end of region because it increased
            (setq end (+ end (- (point) prev-point
                                ;; length of match
                                (- (nth 2 flag) (nth 1 flag)))))
            ;; Update line (move start righshift)
            (setq text (buffer-substring-no-properties (point)
                                                       end)))) )))

(defun org-jira-links-self-insert-handler (&optional arg)
  "Hook, that called after each self-insert symbol.
Check entire line for TASK-<number> not between '[' ']' and not
 between '/' and ']'"
  (interactive)
  (org-jira-links--translate-links-in-region
   ;; translate links only from line beggining to current point position
   ;; so when I'm editing in the middle of line, it won't translate link
   ;; until I finished and moved cursor
    (line-beginning-position) (point)))

(defun org-jira-links-translate-marked-region (&optional arg)
  "Translate all links in marked region"
  (interactive)
  (if (eq (mark) nil) (message "mark is not set")
    (org-jira-links--translate-links-in-region (mark) (point))) )

;;;###autoload
(define-minor-mode org-jira-links-minor-mode
  "Minor mode that automaticaly translate all jira links
(org-jira-links--translate--prefix)<number> in org-mode links
[[https://jira.com/browse/-<number>][TASK-<number>]]."
  :initvalue nil
  :lighter " org-jira-links"
  :keymap (define-keymap
            "C-x j" #'org-jira-links-translate-marked-region)
  (progn
    (if org-jira-links-minor-mode
        (progn
          ;; It generate regex value from
          ;; `org-jira-links--translate-candidate-prefix' everytime minor
          ;; mode is enabled. (TODO: function to regenerate regex)
          (setq-local org-jira-links--regex (org-jira-links--generate-regex))
          (message "org-jira-links minor mode is enabled. Regex: %s"
                   org-jira-links--regex)
          (add-hook 'post-self-insert-hook
                    #'org-jira-links-self-insert-handler 0 t))
      (progn ;; That is how enale or disable
        (message "org-jira-links minor mode is disabled")
        (remove-hook 'post-self-insert-hook
                     #'org-jira-links-self-insert-handler t)))))


(provide 'org-jira-links)
