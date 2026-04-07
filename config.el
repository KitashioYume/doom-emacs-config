;;; $DOOMDIR/config.el -*- lexical-binding: t; -*-

;; Place your private configuration here! Remember, you do not need to run 'doom
;; sync' after modifying this file!


;; Some functionality uses this to identify you, e.g. GPG configuration, email
;; clients, file templates and snippets. It is optional.
;; (setq user-full-name "John Doe"
;;       user-mail-address "john@doe.com")

;; Doom exposes five (optional) variables for controlling fonts in Doom:
;;
;; - `doom-font' -- the primary font to use
;; - `doom-variable-pitch-font' -- a non-monospace font (where applicable)
;; - `doom-big-font' -- used for `doom-big-font-mode'; use this for
;;   presentations or streaming.
;; - `doom-symbol-font' -- for symbols
;; - `doom-serif-font' -- for the `fixed-pitch-serif' face
;;
;; See 'C-h v doom-font' for documentation and more examples of what they
;; accept. For example:
;;
;;(setq doom-font (font-spec :family "Fira Code" :size 12 :weight 'semi-light)
;;      doom-variable-pitch-font (font-spec :family "Fira Sans" :size 13))
;;
;; If you or Emacs can't find your font, use 'M-x describe-font' to look them
;; up, `M-x eval-region' to execute elisp code, and 'M-x doom/reload-font' to
;; refresh your font settings. If Emacs still can't find your font, it likely
;; wasn't installed correctly. Font issues are rarely Doom issues!

;; There are two ways to load a theme. Both assume the theme is installed and
;; available. You can either set `doom-theme' or manually load a theme with the
;; `load-theme' function. This is the default:
(setq doom-theme 'doom-dracula)

;; This determines the style of line numbers in effect. If set to `nil', line
;; numbers are disabled. For relative line numbers, set this to `relative'.
(setq display-line-numbers-type t)

;; If you use `org' and don't want your org files in the default location below,
;; change `org-directory'. It must be set before org loads!
(setq org-directory "~/org/")
(load (expand-file-name "~/quicklisp/slime-helper.el"))
(setq inferior-lisp-program "sbcl")
(add-hook 'lisp-mode-hook (lambda ()
                            (unless (featurep 'slime)
                              (load (expand-file-name "~/quicklisp/slime-helper.el"))
                              (require 'slime-autoloads)
                              (normal-mode))))

(set-frame-parameter nil 'alpha-background 85) ; 85% 的紫色朦胧感
(add-to-list 'default-frame-alist '(alpha-background . 85))

(add-hook 'emacs-startup-hook 'treemacs)
;; Whenever you reconfigure a package, make sure to wrap your config in an
;; `with-eval-after-load' block, otherwise Doom's defaults may override your
;; settings. E.g.
;;
;;   (with-eval-after-load 'PACKAGE
;;     (setq x y))
(add-to-list 'display-buffer-alist
            '("\\*vterm\\*"
               (display-buffer-below-selected . ((window-height . 0.2)))))
;;(set-popup-rule! "^\\*vterm" :side 'bottom :size 0.3 :select t :quit nil)
;;(add-hook 'emacs-startup-hook (lambda () (vterm)))
(setq vterm-shell "/usr/bin/fish")
(setq compilation-ask-about-save nil) ; 编译前不问是否保存
(setq compilation-scroll-output t)   ; 自动滚动显示报错

;; 绑定 F5 为保存并一键编译运行（适合 OI 练习）
(global-set-key (kbd "C-c <f5>")
                (lambda ()
                  (interactive)
                  (save-buffer)
                  (compile (concat "g++ -g " (buffer-file-name) " -o a.out && ./a.out") t)))
;;绑定 C-c C-c 为标准编译（会弹出一个可交互的指令框
(global-set-key (kbd "C-c C-g") #'compile)
(global-set-key (kbd "C-c C-v") #'vterm)
(global-set-key (kbd "C-c C-o") #'ace-swap-window)

(global-set-key (kbd "C-c C-d") #'gdb-many-windows)
;; 为 RealGud 绑定一些好按的快捷键（原生 Emacs 风格）

(setq dap-auto-configure-features '(sessions locals controls tooltip))

(add-hook 'gdb-mode-hook '(lambda ()
			    (define-key c-mode-base-map [(f5)] 'gud-go)
			    (define-key c-mode-base-map [(f7)] 'gud-step)
			    (define-key c-mode-base-map [(f8)] 'gud-next)))
;; (global-set-key [(f5)] 'gud-go)
;; (global-set-key [(f7)] 'gud-step)
;; (global-set-key [(f8)] 'gud-next)


(use-package! multiple-cursors
  :bind (;("C-c d" . mc/mark-next-like-this)      ; 像 VS Code 一样选中下一个
         ("C->" . 'mc/mark-next-like-this)
         ("C-<" . 'mc/mark-previous-like-this)
         ("C-c C-<" . 'mc/mark-all-like-this)
        ; ("C-c m a";. mc/mark-all-like-this)   ; 选中所有匹配项
         ("C-S-<mouse-1>" . mc/add-cursor-on-click))) ; 按住 Ctrl+Shift 点击添加光标

(use-package! tree-sitter
  :hook (cpp-mode . tree-sitter-hl-mode))


(add-hook 'python-mode-hook
          (lambda () (add-hook 'before-save-hook 'blacken-buffer nil t)))

(after! lsp-mode
  (add-to-list 'lsp-language-id-configuration '(emacs-lisp-mode . "emacs-lisp"))
  ;; 或者更彻底一点，直接让 LSP 在 Elisp 模式下保持沉默
  (setq lsp-elisp-extend-analyzer-mode nil))


(after! nix-mode
  ;; 自动缩进设置，让代码看起来整整齐齐
  (setq nix-indent-function 'nix-indent-line)

  ;; 如果可奈酱以后装了 nixfmt（格式化工具）
  ;; 也可以开启“保存即格式化”喵！
  ;; (setq-hook! 'nix-mode-hook +format-with 'nixfmt)
  )
(use-package! gptel
  :config
  ;; 定义后端并显式指定模型列表
  (setq gptel-backend
        (gptel-make-gemini "Gemini"
          :key "AIzaSyCmW4aYxu55GnH1GWAQyMGF1upW4Rovkd8"
          :stream t
          :models '("gemini-2.5-flash" "gemini-2.5-pro" "gemini-3.1-pro"))) ; 把报错提到的也加上

  ;; 设置默认使用的模型
  (setq gptel-model "gemini-1.5-flash"))


(use-package! super-save
  :config
  (super-save-mode +1)
  (setq super-save-auto-save-when-idle t  ; 当你停下打字时自动保存
        super-save-idle-duration 0.5      ; 停顿 0.5 秒就保存，非常丝滑
        auto-save-default nil))           ; 禁用 Emacs 默认的 #文件# 备份，保持目录整洁

(setq lsp-enable-on-type-formatting nil)
(add-hook 'c++-mode-hook #'lsp)
(add-hook 'python-mode-hook #'lsp)
;;(setq lsp-prefer-flymake nil)     ; 推荐使用flycheck

(context-menu-mode 1)
(setq x-gtk-resize-child-frames 'resize-mode)
(setq window-divider-default-places t)
(setq x-gtk-use-system-tooltips nil)
(setq x-gtk-show-hidden-files t)

;; The exceptions to this rule:
;;
;;   - Setting file/directory variables (like `org-directory')
;;   - Setting variables which explicitly tell you to set them before their
;;     package is loaded (see 'C-h v VARIABLE' to look them up).
;;   - Setting doom variables (which start with 'doom-' or '+').
;;
;; Here are some additional functions/macros that will help you configure Doom.
;;
;; - `load!' for loading external *.el files relative to this one
;; - `add-load-path!' for adding directories to the `load-path', relative to
;;   this file. Emacs searches the `load-path' when you load packages with
;;   `require' or `use-package'.
;; - `map!' for binding new keys
;;
;; To get information about any of these functions/macros, move the cursor over
;; the highlighted symbol at press 'K' (non-evil users must press 'C-c c k').
;; This will open documentation for it, including demos of how they are used.
;; Alternatively, use `C-h o' to look up a symbol (functions, variables, faces,
;; etc).
;;
;; You can also try 'gd' (or 'C-c c d') to jump to their definition and see how
;; they are implemented.
