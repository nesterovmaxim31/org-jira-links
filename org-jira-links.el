(defun org-jira-links--locate-translate-candidate (line)
  "In line locate smth like BT-<number> and return string start and
end symbol indexs. If nothing is found -> return nil. If found return
 list ('BT-<number>' , index of first symbol, index of last symbol)"
  (progn
    (if (eq (string-match
             "\\(^\\|[^[/]\\)BT-[0-9]\\{1,10\\}[[:punct:] ]"
             line
             0 nil)
            nil)
        (nil)
      (progn
        ;; We should delete possible space or newline in the start of
        ;; line and punctuation in the end
        (string-match "BT-[0-9]\\{1,10\\}" line 0 nil)
        (list (substring line (match-beginning 0) (match-end 0))
              (match-beginning 0) (match-end 0) )))))


(defun org-jira-links-self-insert-handler ()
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


(define-minor-mode org-jira-links-minor-mode
  "Minor mode that automaticaly translate all BT-<number> in
[[https://jira.com/browse/BT-<number>][BT-<number>]]."
  :initvalue nil
  :lighter " org-jira-links"
  :keymap '(([C-x j] . (lambda () (interactive) (message "Do smth"))))
  (progn
    (message "Mode is enabled")
    ;; add hook
    (add-hook 'post-self-insert-hook #'org-jira-links-self-insert-handler)))
