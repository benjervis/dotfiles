# Print an optspec for argparse to handle cmd's options that are independent of any subcommand.
function __fish_sd_global_optspecs
	string join \n
end

function __fish_sd_needs_command
	# Figure out if the current invocation already has a command.
	set -l cmd (commandline -opc)
	set -e cmd[1]
	argparse -s (__fish_sd_global_optspecs) -- $cmd 2>/dev/null
	or return
	if set -q argv[1]
		# Also print the command, so this can be used to figure out what it is.
		echo $argv[1]
		return 1
	end
	return 0
end

function __fish_sd_using_subcommand
	set -l cmd (__fish_sd_needs_command)
	test -z "$cmd"
	and return 1
	contains -- $cmd[1] $argv
end

complete -c sd -n "__fish_sd_needs_command" -f -a "init" -d 'Create a new stack config (default base: auto-detected from origin/HEAD)'
complete -c sd -n "__fish_sd_needs_command" -f -a "add" -d 'Create a branch off the top of the stack and append to config'
complete -c sd -n "__fish_sd_needs_command" -f -a "rm" -d 'Remove a branch from the config (does NOT delete the local branch)'
complete -c sd -n "__fish_sd_needs_command" -f -a "show" -d 'Print the stack chain in one line'
complete -c sd -n "__fish_sd_needs_command" -f -a "status" -d 'Show per-branch tip + ahead/behind state'
complete -c sd -n "__fish_sd_needs_command" -f -a "rebase" -d 'Rebase every branch in the stack onto its parent'
complete -c sd -n "__fish_sd_needs_command" -f -a "push" -d 'git push --force-with-lease each branch'
complete -c sd -n "__fish_sd_needs_command" -f -a "sync" -d 'Sync the stack: detect merged PRs, clean up, and rebase remaining branches'
complete -c sd -n "__fish_sd_needs_command" -f -a "checkout" -d 'Interactively select and check out a branch from the stack'
complete -c sd -n "__fish_sd_needs_command" -f -a "completions" -d 'Print shell completion script to stdout'
complete -c sd -n "__fish_sd_needs_command" -f -a "help" -d 'Print this message or the help of the given subcommand(s)'
complete -c sd -n "__fish_sd_using_subcommand init" -l base -d 'Override the base branch' -r
complete -c sd -n "__fish_sd_using_subcommand init" -l scan -d 'Walk ancestry from HEAD to base and populate the config'
complete -c sd -n "__fish_sd_using_subcommand status" -l remote -r
complete -c sd -n "__fish_sd_using_subcommand status" -l check -d 'Fetch all stack branches and detect if rebasing is needed'
complete -c sd -n "__fish_sd_using_subcommand rebase" -l remote -r
complete -c sd -n "__fish_sd_using_subcommand rebase" -l no-fetch
complete -c sd -n "__fish_sd_using_subcommand rebase" -l abort
complete -c sd -n "__fish_sd_using_subcommand rebase" -l prefer-remote -d 'If a stack branch has diverged from remote, reset it to the remote version instead of erroring (useful after a force-push by Devin Cloud)'
complete -c sd -n "__fish_sd_using_subcommand push" -l remote -r
complete -c sd -n "__fish_sd_using_subcommand sync" -l remote -r
complete -c sd -n "__fish_sd_using_subcommand help; and not __fish_seen_subcommand_from init add rm show status rebase push sync checkout completions help" -f -a "init" -d 'Create a new stack config (default base: auto-detected from origin/HEAD)'
complete -c sd -n "__fish_sd_using_subcommand help; and not __fish_seen_subcommand_from init add rm show status rebase push sync checkout completions help" -f -a "add" -d 'Create a branch off the top of the stack and append to config'
complete -c sd -n "__fish_sd_using_subcommand help; and not __fish_seen_subcommand_from init add rm show status rebase push sync checkout completions help" -f -a "rm" -d 'Remove a branch from the config (does NOT delete the local branch)'
complete -c sd -n "__fish_sd_using_subcommand help; and not __fish_seen_subcommand_from init add rm show status rebase push sync checkout completions help" -f -a "show" -d 'Print the stack chain in one line'
complete -c sd -n "__fish_sd_using_subcommand help; and not __fish_seen_subcommand_from init add rm show status rebase push sync checkout completions help" -f -a "status" -d 'Show per-branch tip + ahead/behind state'
complete -c sd -n "__fish_sd_using_subcommand help; and not __fish_seen_subcommand_from init add rm show status rebase push sync checkout completions help" -f -a "rebase" -d 'Rebase every branch in the stack onto its parent'
complete -c sd -n "__fish_sd_using_subcommand help; and not __fish_seen_subcommand_from init add rm show status rebase push sync checkout completions help" -f -a "push" -d 'git push --force-with-lease each branch'
complete -c sd -n "__fish_sd_using_subcommand help; and not __fish_seen_subcommand_from init add rm show status rebase push sync checkout completions help" -f -a "sync" -d 'Sync the stack: detect merged PRs, clean up, and rebase remaining branches'
complete -c sd -n "__fish_sd_using_subcommand help; and not __fish_seen_subcommand_from init add rm show status rebase push sync checkout completions help" -f -a "checkout" -d 'Interactively select and check out a branch from the stack'
complete -c sd -n "__fish_sd_using_subcommand help; and not __fish_seen_subcommand_from init add rm show status rebase push sync checkout completions help" -f -a "completions" -d 'Print shell completion script to stdout'
complete -c sd -n "__fish_sd_using_subcommand help; and not __fish_seen_subcommand_from init add rm show status rebase push sync checkout completions help" -f -a "help" -d 'Print this message or the help of the given subcommand(s)'

# --- sd dynamic stack-name completions ---

function __sd_stacks
    set -l root (git rev-parse --show-toplevel 2>/dev/null)
    or return
    for f in $root/.stacks/*
        if test -f $f
            basename $f
        end
    end
end

# Helper: true when the current token position is the first positional
# argument (i.e. the stack name slot) for each subcommand.
function __sd_needs_stack
    set -l cmd (commandline -opc)
    # cmd[1] is "sd", cmd[2] is the subcommand — we need exactly 2 tokens
    # before the current word (no stack yet).
    test (count $cmd) -eq 2
end

# Replace positional completions for every stack-taking subcommand.
for __sd_sub in rebase add rm show status push sync
    complete -c sd -n "__fish_seen_subcommand_from $__sd_sub; and __sd_needs_stack" \
        -f -a "(__sd_stacks)" -d "stack"
end
