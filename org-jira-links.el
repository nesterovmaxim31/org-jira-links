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

;; Installation:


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

(defcustom org-jira-links--jira-url "https://jira.com/browse/"
  "Jira links, so every found translate-candidate would be
transformed to URL using this prefix")

(defcustom org-jira-links--translate-candidate-prefix
  (list "TASK-" "ERROR-")
  "Prefix to find translate-candidate")

;; I think it could be to slow to generate regex every time
(defun org-jira-links--generate-regex ()
  "Generate regular expression from variable
`org-jira-links--translate-candidate-prefix'"
  (progn
    (setq result "")
    (dolist (var org-jira-links--translate-candidate-prefix)
      (if (eq result "")
          (setq result var)
        (setq result (concat result (format "\\|%s" var)))))
    (format "\\(^\\|[^[/]\\)\\(%s\\)[0-9]\\{1,10\\}[[:punct:] ]"
            result)))

(defun org-jira-links--locate-translate-candidate (line)
  "In line locate smth like -<number> and return string start and
end symbol indexs. If nothing is found -> return nil. If found return
 list ('BT-<number>' , index of first symbol, index of last symbol)"
  (progn
    (setq regex (org-jira-links--generate-regex))
    (if (not (eq (string-match
             "\\(^\\|[^[/]\\)BT-[0-9]\\{1,10\\}[[:punct:] ]" 
             line 0 nil)
            nil))
      (progn
        ;; We should delete possible space or newline in the start of
        ;; line and punctuation in the end
        (string-match "BT-[0-9]\\{1,10\\}" line 0 nil)
        (list (substring line (match-beginning 0) (match-end 0))
              (match-beginning 0) (match-end 0) )))))


(defun org-jira-links-self-insert-handler (&optional arg)
  "Hook, that called after each self-insert symbol.
Check entire line for TASK-<number> not between '[' ']' and not
 between '/' and ']'"
  (interactive)
  (save-excursion
    (setq flag t) ;; retval of
    ;; org-jira-links--locate-translate-candidate
    (setq line (buffer-substring
                (line-beginning-position) (line-end-position)))
    (goto-char (line-beginning-position))
    (while flag
      (progn
        ;; flag is = ("BT-... starti endi")
        (setq flag (org-jira-links--locate-translate-candidate line))
        (if (not (eq flag nil))
            (progn ;; Do replace
              ;; replace-string-in-region works very strange, so
              ;; let's user delete region and then insert
              (goto-char (+ (nth 1 flag) (point)))
              (delete-region (point)
                             (+ (point)
                                (- (nth 2 flag) (nth 1 flag))))
              (insert (format
                       "[[https://jira.com/browse/%s][%s]]"
                       (car flag) (car flag)))
              ;; Update line (move start righshift)
              (setq line (buffer-substring (point)
                                           (line-end-position)))))
        )
      )
    )
  )

(defun org-jira-links-translate-links-in-region (&optional start end)
  "Translate all links in marked region"
  (interactive)
  )

;;;###autoload
(define-minor-mode org-jira-links-minor-mode
  "Minor mode that automaticaly translate all TASK-<number> in
[[https://jira.com/browse/TASK-<number>][TASK-<number>]]."
  :initvalue nil
  :lighter " org-jira-links"
  :keymap (define-keymap
            "C-x j" (lambda (arg) (message "Hello everyone")))
  (progn
    (if org-jira-links-minor-mode
        (progn
          (message "Mode is enabled")
          (add-hook 'post-self-insert-hook
                    #'org-jira-links-self-insert-handler))
      (progn
        (message "Mode is disabled") ;; That is how enale or disable
        (remove-hook 'post-self-insert-hook
                     #'org-jira-links-self-insert-handler)))))

    ;; add hook
    

(provide 'org-jira-links)

;; Do smth like that:
;; (push 'localdir' load-path)
;; add provide
;; 
