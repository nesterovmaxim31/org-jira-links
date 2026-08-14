(defun org-jira-links--locate-translate-candidate (line)
  "In line locate smth like BT-<number> in line and return string and start
symbol index. If nothing is found -> return nil"
  (progn
    (setq startp (string-match-p "[^[/]BT-[0-9]\\{1,10\\}[ .,;\n]+" line))
    (if (eq startp nil) (nil)
      (progn (setq BTbig (substring BTbig startp (length BTbig)))
             (setq endp (string-match-p "[ ,.;\n]" BTbig))
             (if (eq endp nil) (message "Not found end")
               (cons (substring BTbig 0 endp) (+ startp endp)))))))


(defun org-jira-links-self-insert-handler (&optional arg)
  "Hook, that called after each self-insert symbol.
Check entire line for BT-<number> not between '[' ']' and not
 between '/' and ']'"
  (interactive)
  (progn
    ))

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
