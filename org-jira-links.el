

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
  "In line locate smth like BT-<number> and return string start and
end symbol indexs. If nothing is found -> return nil. If found return
 list ('BT-<number>' , index of first symbol, index of last symbol)"
  (progn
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
Check entire line for BT-<number> not between '[' ']' and not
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

;;;###autoload
(define-minor-mode org-jira-links-minor-mode
  "Minor mode that automaticaly translate all BT-<number> in
[[https://jira.com/browse/BT-<number>][BT-<number>]]."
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
    

