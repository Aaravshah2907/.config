# Print an optspec for argparse to handle cmd's options that are independent of any subcommand.
function __fish_walnut_global_optspecs
    string join \n db= diesel= config= clean h/help V/version
end

function __fish_walnut_needs_command
    # Figure out if the current invocation already has a command.
    set -l cmd (commandline -opc)
    set -e cmd[1]
    argparse -s (__fish_walnut_global_optspecs) -- $cmd 2>/dev/null
    or return
    if set -q argv[1]
        # Also print the command, so this can be used to figure out what it is.
        echo $argv[1]
        return 1
    end
    return 0
end

function __fish_walnut_using_subcommand
    set -l cmd (__fish_walnut_needs_command)
    test -z "$cmd"
    and return 1
    contains -- $cmd[1] $argv
end

complete -c walnut -n "__fish_walnut_needs_command" -l db -d 'Path to a SQLite database file (defaults to walnut.db if persistent)' -r -F
complete -c walnut -n "__fish_walnut_needs_command" -l diesel -d 'Use the Diesel ORM backend instead of the default rusqlite backend' -r -F
complete -c walnut -n "__fish_walnut_needs_command" -l config -d 'Path to configuration TOML file (default: ~/.config/walnut/config.toml)' -r -F
complete -c walnut -n "__fish_walnut_needs_command" -l clean -d 'Start a clean personal database (seeds standard categories without demo transactions)'
complete -c walnut -n "__fish_walnut_needs_command" -s h -l help -d 'Print help (see more with \'--help\')'
complete -c walnut -n "__fish_walnut_needs_command" -s V -l version -d 'Print version'
complete -c walnut -n "__fish_walnut_needs_command" -f -a "add" -d 'Quickly record a new transaction without launching the full TUI'
complete -c walnut -n "__fish_walnut_needs_command" -f -a "export" -d 'Export transactions matching optional filters to CSV or JSON'
complete -c walnut -n "__fish_walnut_needs_command" -f -a "import" -d 'Import transactions from CSV/JSON or core data from a Cashew SQLite backup'
complete -c walnut -n "__fish_walnut_needs_command" -f -a "backup" -d 'Create an atomic live backup of the SQLite database'
complete -c walnut -n "__fish_walnut_needs_command" -f -a "search" -d 'Search transactions using full-text search (SQLite FTS5)'
complete -c walnut -n "__fish_walnut_needs_command" -f -a "summary" -d 'Print financial summary: net worth, account balances, and recent cashflow'
complete -c walnut -n "__fish_walnut_needs_command" -f -a "config" -d 'Manage user configuration and customizations (get, set, list)'
complete -c walnut -n "__fish_walnut_needs_command" -f -a "completions" -d 'Generate shell autocompletion script for zsh, bash, fish, or powershell'
complete -c walnut -n "__fish_walnut_needs_command" -f -a "setup" -d 'Run the interactive onboarding and setup wizard'
complete -c walnut -n "__fish_walnut_needs_command" -f -a "doctor" -d 'Check SQLite database health, foreign-key constraints, and rebuild FTS5 search index'
complete -c walnut -n "__fish_walnut_needs_command" -f -a "vacuum" -d 'Optimize SQLite storage, shrink file size, and defragment database'
complete -c walnut -n "__fish_walnut_needs_command" -f -a "account" -d 'Manage financial accounts (list, add, edit)'
complete -c walnut -n "__fish_walnut_needs_command" -f -a "category" -d 'Manage expense and income categories (list, add, edit)'
complete -c walnut -n "__fish_walnut_needs_command" -f -a "analytics" -d 'Predictive cashflow forecasting, runway clock, subscription audit, and anomaly detection'
complete -c walnut -n "__fish_walnut_needs_command" -f -a "budget" -d 'Manage spending budgets and limits (list, add, edit, delete)'
complete -c walnut -n "__fish_walnut_needs_command" -f -a "goal" -d 'Manage savings and financial goals (list, add, edit, delete)'
complete -c walnut -n "__fish_walnut_needs_command" -f -a "transfer" -d 'Transfer funds between two accounts'
complete -c walnut -n "__fish_walnut_needs_command" -f -a "theme" -d 'Manage visual themes (list available themes, install theme files, or activate a theme)'
complete -c walnut -n "__fish_walnut_needs_command" -f -a "settings" -d 'Interactive settings manager (pop up an interactive UI to edit and view all settings)'
complete -c walnut -n "__fish_walnut_needs_command" -f -a "recurring" -d 'Manage recurring transaction schedules and subscriptions (list, add, edit, materialize)'
complete -c walnut -n "__fish_walnut_needs_command" -f -a "web" -d 'Run the browser application and its local API server'
complete -c walnut -n "__fish_walnut_needs_command" -f -a "help" -d 'Print this message or the help of the given subcommand(s)'
complete -c walnut -n "__fish_walnut_using_subcommand add" -s a -l account -d 'Account name or ID to charge/credit (defaults to first active account)' -r
complete -c walnut -n "__fish_walnut_using_subcommand add" -s c -l category -d 'Category name or ID (defaults to auto-detection from title)' -r
complete -c walnut -n "__fish_walnut_using_subcommand add" -l currency -d 'Currency code (USD, EUR, GBP, JPY, etc. Defaults to account currency)' -r
complete -c walnut -n "__fish_walnut_using_subcommand add" -s d -l date -d 'Date of the transaction in YYYY-MM-DD format (defaults to today)' -r
complete -c walnut -n "__fish_walnut_using_subcommand add" -s n -l note -d 'Optional note or description' -r
complete -c walnut -n "__fish_walnut_using_subcommand add" -s t -l tags -d 'Tags separated by commas (e.g., "trip,vacation")' -r
complete -c walnut -n "__fish_walnut_using_subcommand add" -s r -l repeat -d 'Repeating schedule frequency: monthly, bi-weekly, weekly, quarterly, yearly, daily' -r
complete -c walnut -n "__fish_walnut_using_subcommand add" -l end -d 'Optional end date for recurring transactions (YYYY-MM-DD)' -r
complete -c walnut -n "__fish_walnut_using_subcommand add" -l count -d 'Optional fixed installment count for recurring transactions (e.g. 24)' -r
complete -c walnut -n "__fish_walnut_using_subcommand add" -l db -d 'Path to a SQLite database file (defaults to walnut.db if persistent)' -r -F
complete -c walnut -n "__fish_walnut_using_subcommand add" -l diesel -d 'Use the Diesel ORM backend instead of the default rusqlite backend' -r -F
complete -c walnut -n "__fish_walnut_using_subcommand add" -l config -d 'Path to configuration TOML file (default: ~/.config/walnut/config.toml)' -r -F
complete -c walnut -n "__fish_walnut_using_subcommand add" -l clean -d 'Start a clean personal database (seeds standard categories without demo transactions)'
complete -c walnut -n "__fish_walnut_using_subcommand add" -s h -l help -d 'Print help'
complete -c walnut -n "__fish_walnut_using_subcommand export" -l format -d 'Export format: csv or json (inferred from file extension if file given)' -r -f -a "csv\t''
json\t''"
complete -c walnut -n "__fish_walnut_using_subcommand export" -l db -d 'Path to a SQLite database file (defaults to walnut.db if persistent)' -r -F
complete -c walnut -n "__fish_walnut_using_subcommand export" -l diesel -d 'Use the Diesel ORM backend instead of the default rusqlite backend' -r -F
complete -c walnut -n "__fish_walnut_using_subcommand export" -l config -d 'Path to configuration TOML file (default: ~/.config/walnut/config.toml)' -r -F
complete -c walnut -n "__fish_walnut_using_subcommand export" -l clean -d 'Start a clean personal database (seeds standard categories without demo transactions)'
complete -c walnut -n "__fish_walnut_using_subcommand export" -s h -l help -d 'Print help'
complete -c walnut -n "__fish_walnut_using_subcommand import" -l db -d 'Path to a SQLite database file (defaults to walnut.db if persistent)' -r -F
complete -c walnut -n "__fish_walnut_using_subcommand import" -l diesel -d 'Use the Diesel ORM backend instead of the default rusqlite backend' -r -F
complete -c walnut -n "__fish_walnut_using_subcommand import" -l config -d 'Path to configuration TOML file (default: ~/.config/walnut/config.toml)' -r -F
complete -c walnut -n "__fish_walnut_using_subcommand import" -l dry-run -d 'Preview Cashew counts and conversion warnings without importing; only applies to SQLite backups'
complete -c walnut -n "__fish_walnut_using_subcommand import" -l update -d 'Update existing accounts, categories, budgets, and goals from a Cashew SQLite backup (auto-backs up first)'
complete -c walnut -n "__fish_walnut_using_subcommand import" -l clean -d 'Start a clean personal database (seeds standard categories without demo transactions)'
complete -c walnut -n "__fish_walnut_using_subcommand import" -s h -l help -d 'Print help'
complete -c walnut -n "__fish_walnut_using_subcommand backup" -l db -d 'Path to a SQLite database file (defaults to walnut.db if persistent)' -r -F
complete -c walnut -n "__fish_walnut_using_subcommand backup" -l diesel -d 'Use the Diesel ORM backend instead of the default rusqlite backend' -r -F
complete -c walnut -n "__fish_walnut_using_subcommand backup" -l config -d 'Path to configuration TOML file (default: ~/.config/walnut/config.toml)' -r -F
complete -c walnut -n "__fish_walnut_using_subcommand backup" -l clean -d 'Start a clean personal database (seeds standard categories without demo transactions)'
complete -c walnut -n "__fish_walnut_using_subcommand backup" -s h -l help -d 'Print help'
complete -c walnut -n "__fish_walnut_using_subcommand search" -s l -l limit -d 'Maximum number of matching transactions to return' -r
complete -c walnut -n "__fish_walnut_using_subcommand search" -s f -l flow -d 'Filter by flow: expense, income, investment, transfer' -r -f -a "expense\t''
income\t''
investment\t''
transfer\t''"
complete -c walnut -n "__fish_walnut_using_subcommand search" -s a -l account -d 'Filter by account name or ID' -r
complete -c walnut -n "__fish_walnut_using_subcommand search" -l db -d 'Path to a SQLite database file (defaults to walnut.db if persistent)' -r -F
complete -c walnut -n "__fish_walnut_using_subcommand search" -l diesel -d 'Use the Diesel ORM backend instead of the default rusqlite backend' -r -F
complete -c walnut -n "__fish_walnut_using_subcommand search" -l config -d 'Path to configuration TOML file (default: ~/.config/walnut/config.toml)' -r -F
complete -c walnut -n "__fish_walnut_using_subcommand search" -l recurring -d 'Show only recurring transaction schedules'
complete -c walnut -n "__fish_walnut_using_subcommand search" -l clean -d 'Start a clean personal database (seeds standard categories without demo transactions)'
complete -c walnut -n "__fish_walnut_using_subcommand search" -s h -l help -d 'Print help'
complete -c walnut -n "__fish_walnut_using_subcommand summary" -l db -d 'Path to a SQLite database file (defaults to walnut.db if persistent)' -r -F
complete -c walnut -n "__fish_walnut_using_subcommand summary" -l diesel -d 'Use the Diesel ORM backend instead of the default rusqlite backend' -r -F
complete -c walnut -n "__fish_walnut_using_subcommand summary" -l config -d 'Path to configuration TOML file (default: ~/.config/walnut/config.toml)' -r -F
complete -c walnut -n "__fish_walnut_using_subcommand summary" -l clean -d 'Start a clean personal database (seeds standard categories without demo transactions)'
complete -c walnut -n "__fish_walnut_using_subcommand summary" -s h -l help -d 'Print help'
complete -c walnut -n "__fish_walnut_using_subcommand config; and not __fish_seen_subcommand_from get set list help" -l db -d 'Path to a SQLite database file (defaults to walnut.db if persistent)' -r -F
complete -c walnut -n "__fish_walnut_using_subcommand config; and not __fish_seen_subcommand_from get set list help" -l diesel -d 'Use the Diesel ORM backend instead of the default rusqlite backend' -r -F
complete -c walnut -n "__fish_walnut_using_subcommand config; and not __fish_seen_subcommand_from get set list help" -l config -d 'Path to configuration TOML file (default: ~/.config/walnut/config.toml)' -r -F
complete -c walnut -n "__fish_walnut_using_subcommand config; and not __fish_seen_subcommand_from get set list help" -l clean -d 'Start a clean personal database (seeds standard categories without demo transactions)'
complete -c walnut -n "__fish_walnut_using_subcommand config; and not __fish_seen_subcommand_from get set list help" -s h -l help -d 'Print help'
complete -c walnut -n "__fish_walnut_using_subcommand config; and not __fish_seen_subcommand_from get set list help" -f -a "get" -d 'Get the current value of a configuration key'
complete -c walnut -n "__fish_walnut_using_subcommand config; and not __fish_seen_subcommand_from get set list help" -f -a "set" -d 'Set a configuration key to a new value'
complete -c walnut -n "__fish_walnut_using_subcommand config; and not __fish_seen_subcommand_from get set list help" -f -a "list" -d 'List all configured preferences and customization values'
complete -c walnut -n "__fish_walnut_using_subcommand config; and not __fish_seen_subcommand_from get set list help" -f -a "help" -d 'Print this message or the help of the given subcommand(s)'
complete -c walnut -n "__fish_walnut_using_subcommand config; and __fish_seen_subcommand_from get" -l db -d 'Path to a SQLite database file (defaults to walnut.db if persistent)' -r -F
complete -c walnut -n "__fish_walnut_using_subcommand config; and __fish_seen_subcommand_from get" -l diesel -d 'Use the Diesel ORM backend instead of the default rusqlite backend' -r -F
complete -c walnut -n "__fish_walnut_using_subcommand config; and __fish_seen_subcommand_from get" -l config -d 'Path to configuration TOML file (default: ~/.config/walnut/config.toml)' -r -F
complete -c walnut -n "__fish_walnut_using_subcommand config; and __fish_seen_subcommand_from get" -l clean -d 'Start a clean personal database (seeds standard categories without demo transactions)'
complete -c walnut -n "__fish_walnut_using_subcommand config; and __fish_seen_subcommand_from get" -s h -l help -d 'Print help'
complete -c walnut -n "__fish_walnut_using_subcommand config; and __fish_seen_subcommand_from set" -l db -d 'Path to a SQLite database file (defaults to walnut.db if persistent)' -r -F
complete -c walnut -n "__fish_walnut_using_subcommand config; and __fish_seen_subcommand_from set" -l diesel -d 'Use the Diesel ORM backend instead of the default rusqlite backend' -r -F
complete -c walnut -n "__fish_walnut_using_subcommand config; and __fish_seen_subcommand_from set" -l config -d 'Path to configuration TOML file (default: ~/.config/walnut/config.toml)' -r -F
complete -c walnut -n "__fish_walnut_using_subcommand config; and __fish_seen_subcommand_from set" -l clean -d 'Start a clean personal database (seeds standard categories without demo transactions)'
complete -c walnut -n "__fish_walnut_using_subcommand config; and __fish_seen_subcommand_from set" -s h -l help -d 'Print help'
complete -c walnut -n "__fish_walnut_using_subcommand config; and __fish_seen_subcommand_from list" -l db -d 'Path to a SQLite database file (defaults to walnut.db if persistent)' -r -F
complete -c walnut -n "__fish_walnut_using_subcommand config; and __fish_seen_subcommand_from list" -l diesel -d 'Use the Diesel ORM backend instead of the default rusqlite backend' -r -F
complete -c walnut -n "__fish_walnut_using_subcommand config; and __fish_seen_subcommand_from list" -l config -d 'Path to configuration TOML file (default: ~/.config/walnut/config.toml)' -r -F
complete -c walnut -n "__fish_walnut_using_subcommand config; and __fish_seen_subcommand_from list" -l clean -d 'Start a clean personal database (seeds standard categories without demo transactions)'
complete -c walnut -n "__fish_walnut_using_subcommand config; and __fish_seen_subcommand_from list" -s h -l help -d 'Print help'
complete -c walnut -n "__fish_walnut_using_subcommand config; and __fish_seen_subcommand_from help" -f -a "get" -d 'Get the current value of a configuration key'
complete -c walnut -n "__fish_walnut_using_subcommand config; and __fish_seen_subcommand_from help" -f -a "set" -d 'Set a configuration key to a new value'
complete -c walnut -n "__fish_walnut_using_subcommand config; and __fish_seen_subcommand_from help" -f -a "list" -d 'List all configured preferences and customization values'
complete -c walnut -n "__fish_walnut_using_subcommand config; and __fish_seen_subcommand_from help" -f -a "help" -d 'Print this message or the help of the given subcommand(s)'
complete -c walnut -n "__fish_walnut_using_subcommand completions" -l db -d 'Path to a SQLite database file (defaults to walnut.db if persistent)' -r -F
complete -c walnut -n "__fish_walnut_using_subcommand completions" -l diesel -d 'Use the Diesel ORM backend instead of the default rusqlite backend' -r -F
complete -c walnut -n "__fish_walnut_using_subcommand completions" -l config -d 'Path to configuration TOML file (default: ~/.config/walnut/config.toml)' -r -F
complete -c walnut -n "__fish_walnut_using_subcommand completions" -l clean -d 'Start a clean personal database (seeds standard categories without demo transactions)'
complete -c walnut -n "__fish_walnut_using_subcommand completions" -s h -l help -d 'Print help'
complete -c walnut -n "__fish_walnut_using_subcommand setup" -l db -d 'Path to a SQLite database file (defaults to walnut.db if persistent)' -r -F
complete -c walnut -n "__fish_walnut_using_subcommand setup" -l diesel -d 'Use the Diesel ORM backend instead of the default rusqlite backend' -r -F
complete -c walnut -n "__fish_walnut_using_subcommand setup" -l config -d 'Path to configuration TOML file (default: ~/.config/walnut/config.toml)' -r -F
complete -c walnut -n "__fish_walnut_using_subcommand setup" -l clean -d 'Start a clean personal database (seeds standard categories without demo transactions)'
complete -c walnut -n "__fish_walnut_using_subcommand setup" -s h -l help -d 'Print help'
complete -c walnut -n "__fish_walnut_using_subcommand doctor" -l db -d 'Path to a SQLite database file (defaults to walnut.db if persistent)' -r -F
complete -c walnut -n "__fish_walnut_using_subcommand doctor" -l diesel -d 'Use the Diesel ORM backend instead of the default rusqlite backend' -r -F
complete -c walnut -n "__fish_walnut_using_subcommand doctor" -l config -d 'Path to configuration TOML file (default: ~/.config/walnut/config.toml)' -r -F
complete -c walnut -n "__fish_walnut_using_subcommand doctor" -l rebuild-fts -d 'Automatically rebuild the SQLite FTS5 search index'
complete -c walnut -n "__fish_walnut_using_subcommand doctor" -l clean -d 'Start a clean personal database (seeds standard categories without demo transactions)'
complete -c walnut -n "__fish_walnut_using_subcommand doctor" -s h -l help -d 'Print help'
complete -c walnut -n "__fish_walnut_using_subcommand vacuum" -l db -d 'Path to a SQLite database file (defaults to walnut.db if persistent)' -r -F
complete -c walnut -n "__fish_walnut_using_subcommand vacuum" -l diesel -d 'Use the Diesel ORM backend instead of the default rusqlite backend' -r -F
complete -c walnut -n "__fish_walnut_using_subcommand vacuum" -l config -d 'Path to configuration TOML file (default: ~/.config/walnut/config.toml)' -r -F
complete -c walnut -n "__fish_walnut_using_subcommand vacuum" -l clean -d 'Start a clean personal database (seeds standard categories without demo transactions)'
complete -c walnut -n "__fish_walnut_using_subcommand vacuum" -s h -l help -d 'Print help'
complete -c walnut -n "__fish_walnut_using_subcommand account; and not __fish_seen_subcommand_from list add edit delete help" -l db -d 'Path to a SQLite database file (defaults to walnut.db if persistent)' -r -F
complete -c walnut -n "__fish_walnut_using_subcommand account; and not __fish_seen_subcommand_from list add edit delete help" -l diesel -d 'Use the Diesel ORM backend instead of the default rusqlite backend' -r -F
complete -c walnut -n "__fish_walnut_using_subcommand account; and not __fish_seen_subcommand_from list add edit delete help" -l config -d 'Path to configuration TOML file (default: ~/.config/walnut/config.toml)' -r -F
complete -c walnut -n "__fish_walnut_using_subcommand account; and not __fish_seen_subcommand_from list add edit delete help" -l clean -d 'Start a clean personal database (seeds standard categories without demo transactions)'
complete -c walnut -n "__fish_walnut_using_subcommand account; and not __fish_seen_subcommand_from list add edit delete help" -s h -l help -d 'Print help'
complete -c walnut -n "__fish_walnut_using_subcommand account; and not __fish_seen_subcommand_from list add edit delete help" -f -a "list" -d 'List all financial accounts with their balances and details'
complete -c walnut -n "__fish_walnut_using_subcommand account; and not __fish_seen_subcommand_from list add edit delete help" -f -a "add" -d 'Add a new account (interactive prompt if flags omitted)'
complete -c walnut -n "__fish_walnut_using_subcommand account; and not __fish_seen_subcommand_from list add edit delete help" -f -a "edit" -d 'Edit an existing account by ID or name'
complete -c walnut -n "__fish_walnut_using_subcommand account; and not __fish_seen_subcommand_from list add edit delete help" -f -a "delete" -d 'Delete an account by ID or name'
complete -c walnut -n "__fish_walnut_using_subcommand account; and not __fish_seen_subcommand_from list add edit delete help" -f -a "help" -d 'Print this message or the help of the given subcommand(s)'
complete -c walnut -n "__fish_walnut_using_subcommand account; and __fish_seen_subcommand_from list" -l db -d 'Path to a SQLite database file (defaults to walnut.db if persistent)' -r -F
complete -c walnut -n "__fish_walnut_using_subcommand account; and __fish_seen_subcommand_from list" -l diesel -d 'Use the Diesel ORM backend instead of the default rusqlite backend' -r -F
complete -c walnut -n "__fish_walnut_using_subcommand account; and __fish_seen_subcommand_from list" -l config -d 'Path to configuration TOML file (default: ~/.config/walnut/config.toml)' -r -F
complete -c walnut -n "__fish_walnut_using_subcommand account; and __fish_seen_subcommand_from list" -l clean -d 'Start a clean personal database (seeds standard categories without demo transactions)'
complete -c walnut -n "__fish_walnut_using_subcommand account; and __fish_seen_subcommand_from list" -s h -l help -d 'Print help'
complete -c walnut -n "__fish_walnut_using_subcommand account; and __fish_seen_subcommand_from add" -s n -l name -d 'Account name' -r
complete -c walnut -n "__fish_walnut_using_subcommand account; and __fish_seen_subcommand_from add" -s k -l kind -d 'Account kind: cash, checking, savings, credit_card, investment' -r -f -a "cash\t''
checking\t''
current\t''
salaried\t''
expense\t''
savings\t''
credit-card\t''
investment\t''
loan\t''
mortgage\t''
other\t''"
complete -c walnut -n "__fish_walnut_using_subcommand account; and __fish_seen_subcommand_from add" -s c -l currency -d '3-letter currency code (e.g. USD, EUR, INR)' -r
complete -c walnut -n "__fish_walnut_using_subcommand account; and __fish_seen_subcommand_from add" -s o -l opening -d 'Opening balance (e.g. 1000.00)' -r
complete -c walnut -n "__fish_walnut_using_subcommand account; and __fish_seen_subcommand_from add" -l db -d 'Path to a SQLite database file (defaults to walnut.db if persistent)' -r -F
complete -c walnut -n "__fish_walnut_using_subcommand account; and __fish_seen_subcommand_from add" -l diesel -d 'Use the Diesel ORM backend instead of the default rusqlite backend' -r -F
complete -c walnut -n "__fish_walnut_using_subcommand account; and __fish_seen_subcommand_from add" -l config -d 'Path to configuration TOML file (default: ~/.config/walnut/config.toml)' -r -F
complete -c walnut -n "__fish_walnut_using_subcommand account; and __fish_seen_subcommand_from add" -l clean -d 'Start a clean personal database (seeds standard categories without demo transactions)'
complete -c walnut -n "__fish_walnut_using_subcommand account; and __fish_seen_subcommand_from add" -s h -l help -d 'Print help'
complete -c walnut -n "__fish_walnut_using_subcommand account; and __fish_seen_subcommand_from edit" -s n -l name -d 'New name for the account' -r
complete -c walnut -n "__fish_walnut_using_subcommand account; and __fish_seen_subcommand_from edit" -s k -l kind -d 'Change account kind' -r -f -a "cash\t''
checking\t''
current\t''
salaried\t''
expense\t''
savings\t''
credit-card\t''
investment\t''
loan\t''
mortgage\t''
other\t''"
complete -c walnut -n "__fish_walnut_using_subcommand account; and __fish_seen_subcommand_from edit" -s a -l archived -d 'Set archived status (true or false)' -r -f -a "true\t''
false\t''"
complete -c walnut -n "__fish_walnut_using_subcommand account; and __fish_seen_subcommand_from edit" -l db -d 'Path to a SQLite database file (defaults to walnut.db if persistent)' -r -F
complete -c walnut -n "__fish_walnut_using_subcommand account; and __fish_seen_subcommand_from edit" -l diesel -d 'Use the Diesel ORM backend instead of the default rusqlite backend' -r -F
complete -c walnut -n "__fish_walnut_using_subcommand account; and __fish_seen_subcommand_from edit" -l config -d 'Path to configuration TOML file (default: ~/.config/walnut/config.toml)' -r -F
complete -c walnut -n "__fish_walnut_using_subcommand account; and __fish_seen_subcommand_from edit" -l clean -d 'Start a clean personal database (seeds standard categories without demo transactions)'
complete -c walnut -n "__fish_walnut_using_subcommand account; and __fish_seen_subcommand_from edit" -s h -l help -d 'Print help'
complete -c walnut -n "__fish_walnut_using_subcommand account; and __fish_seen_subcommand_from delete" -l db -d 'Path to a SQLite database file (defaults to walnut.db if persistent)' -r -F
complete -c walnut -n "__fish_walnut_using_subcommand account; and __fish_seen_subcommand_from delete" -l diesel -d 'Use the Diesel ORM backend instead of the default rusqlite backend' -r -F
complete -c walnut -n "__fish_walnut_using_subcommand account; and __fish_seen_subcommand_from delete" -l config -d 'Path to configuration TOML file (default: ~/.config/walnut/config.toml)' -r -F
complete -c walnut -n "__fish_walnut_using_subcommand account; and __fish_seen_subcommand_from delete" -s f -l force -d 'Force deletion without confirmation prompt'
complete -c walnut -n "__fish_walnut_using_subcommand account; and __fish_seen_subcommand_from delete" -l clean -d 'Start a clean personal database (seeds standard categories without demo transactions)'
complete -c walnut -n "__fish_walnut_using_subcommand account; and __fish_seen_subcommand_from delete" -s h -l help -d 'Print help'
complete -c walnut -n "__fish_walnut_using_subcommand account; and __fish_seen_subcommand_from help" -f -a "list" -d 'List all financial accounts with their balances and details'
complete -c walnut -n "__fish_walnut_using_subcommand account; and __fish_seen_subcommand_from help" -f -a "add" -d 'Add a new account (interactive prompt if flags omitted)'
complete -c walnut -n "__fish_walnut_using_subcommand account; and __fish_seen_subcommand_from help" -f -a "edit" -d 'Edit an existing account by ID or name'
complete -c walnut -n "__fish_walnut_using_subcommand account; and __fish_seen_subcommand_from help" -f -a "delete" -d 'Delete an account by ID or name'
complete -c walnut -n "__fish_walnut_using_subcommand account; and __fish_seen_subcommand_from help" -f -a "help" -d 'Print this message or the help of the given subcommand(s)'
complete -c walnut -n "__fish_walnut_using_subcommand category; and not __fish_seen_subcommand_from list add edit delete learn help" -l db -d 'Path to a SQLite database file (defaults to walnut.db if persistent)' -r -F
complete -c walnut -n "__fish_walnut_using_subcommand category; and not __fish_seen_subcommand_from list add edit delete learn help" -l diesel -d 'Use the Diesel ORM backend instead of the default rusqlite backend' -r -F
complete -c walnut -n "__fish_walnut_using_subcommand category; and not __fish_seen_subcommand_from list add edit delete learn help" -l config -d 'Path to configuration TOML file (default: ~/.config/walnut/config.toml)' -r -F
complete -c walnut -n "__fish_walnut_using_subcommand category; and not __fish_seen_subcommand_from list add edit delete learn help" -l clean -d 'Start a clean personal database (seeds standard categories without demo transactions)'
complete -c walnut -n "__fish_walnut_using_subcommand category; and not __fish_seen_subcommand_from list add edit delete learn help" -s h -l help -d 'Print help'
complete -c walnut -n "__fish_walnut_using_subcommand category; and not __fish_seen_subcommand_from list add edit delete learn help" -f -a "list" -d 'List all categories with their flow, icon, and hierarchy'
complete -c walnut -n "__fish_walnut_using_subcommand category; and not __fish_seen_subcommand_from list add edit delete learn help" -f -a "add" -d 'Add a new category (interactive prompt if flags omitted)'
complete -c walnut -n "__fish_walnut_using_subcommand category; and not __fish_seen_subcommand_from list add edit delete learn help" -f -a "edit" -d 'Edit an existing category by ID or name'
complete -c walnut -n "__fish_walnut_using_subcommand category; and not __fish_seen_subcommand_from list add edit delete learn help" -f -a "delete" -d 'Delete a category by ID or name'
complete -c walnut -n "__fish_walnut_using_subcommand category; and not __fish_seen_subcommand_from list add edit delete learn help" -f -a "learn" -d 'Train auto-categorization associations from historical transactions'
complete -c walnut -n "__fish_walnut_using_subcommand category; and not __fish_seen_subcommand_from list add edit delete learn help" -f -a "help" -d 'Print this message or the help of the given subcommand(s)'
complete -c walnut -n "__fish_walnut_using_subcommand category; and __fish_seen_subcommand_from list" -l db -d 'Path to a SQLite database file (defaults to walnut.db if persistent)' -r -F
complete -c walnut -n "__fish_walnut_using_subcommand category; and __fish_seen_subcommand_from list" -l diesel -d 'Use the Diesel ORM backend instead of the default rusqlite backend' -r -F
complete -c walnut -n "__fish_walnut_using_subcommand category; and __fish_seen_subcommand_from list" -l config -d 'Path to configuration TOML file (default: ~/.config/walnut/config.toml)' -r -F
complete -c walnut -n "__fish_walnut_using_subcommand category; and __fish_seen_subcommand_from list" -l clean -d 'Start a clean personal database (seeds standard categories without demo transactions)'
complete -c walnut -n "__fish_walnut_using_subcommand category; and __fish_seen_subcommand_from list" -s h -l help -d 'Print help'
complete -c walnut -n "__fish_walnut_using_subcommand category; and __fish_seen_subcommand_from add" -s n -l name -d 'Category name' -r
complete -c walnut -n "__fish_walnut_using_subcommand category; and __fish_seen_subcommand_from add" -s f -l flow -d 'Flow: expense or income' -r -f -a "expense\t''
income\t''
investment\t''
transfer\t''"
complete -c walnut -n "__fish_walnut_using_subcommand category; and __fish_seen_subcommand_from add" -s i -l icon -d 'Icon emoji (e.g. 🍔, 🏠, 💼)' -r
complete -c walnut -n "__fish_walnut_using_subcommand category; and __fish_seen_subcommand_from add" -s c -l color -d 'Hex color code (e.g. #3b82f6)' -r
complete -c walnut -n "__fish_walnut_using_subcommand category; and __fish_seen_subcommand_from add" -s p -l parent -d 'Parent category ID or name (optional)' -r
complete -c walnut -n "__fish_walnut_using_subcommand category; and __fish_seen_subcommand_from add" -l db -d 'Path to a SQLite database file (defaults to walnut.db if persistent)' -r -F
complete -c walnut -n "__fish_walnut_using_subcommand category; and __fish_seen_subcommand_from add" -l diesel -d 'Use the Diesel ORM backend instead of the default rusqlite backend' -r -F
complete -c walnut -n "__fish_walnut_using_subcommand category; and __fish_seen_subcommand_from add" -l config -d 'Path to configuration TOML file (default: ~/.config/walnut/config.toml)' -r -F
complete -c walnut -n "__fish_walnut_using_subcommand category; and __fish_seen_subcommand_from add" -l clean -d 'Start a clean personal database (seeds standard categories without demo transactions)'
complete -c walnut -n "__fish_walnut_using_subcommand category; and __fish_seen_subcommand_from add" -s h -l help -d 'Print help'
complete -c walnut -n "__fish_walnut_using_subcommand category; and __fish_seen_subcommand_from edit" -s n -l name -d 'New name for the category' -r
complete -c walnut -n "__fish_walnut_using_subcommand category; and __fish_seen_subcommand_from edit" -s i -l icon -d 'New icon emoji' -r
complete -c walnut -n "__fish_walnut_using_subcommand category; and __fish_seen_subcommand_from edit" -s c -l color -d 'New hex color code' -r
complete -c walnut -n "__fish_walnut_using_subcommand category; and __fish_seen_subcommand_from edit" -s p -l parent -d 'Change parent category ID or name ("none" to clear)' -r
complete -c walnut -n "__fish_walnut_using_subcommand category; and __fish_seen_subcommand_from edit" -l db -d 'Path to a SQLite database file (defaults to walnut.db if persistent)' -r -F
complete -c walnut -n "__fish_walnut_using_subcommand category; and __fish_seen_subcommand_from edit" -l diesel -d 'Use the Diesel ORM backend instead of the default rusqlite backend' -r -F
complete -c walnut -n "__fish_walnut_using_subcommand category; and __fish_seen_subcommand_from edit" -l config -d 'Path to configuration TOML file (default: ~/.config/walnut/config.toml)' -r -F
complete -c walnut -n "__fish_walnut_using_subcommand category; and __fish_seen_subcommand_from edit" -l clean -d 'Start a clean personal database (seeds standard categories without demo transactions)'
complete -c walnut -n "__fish_walnut_using_subcommand category; and __fish_seen_subcommand_from edit" -s h -l help -d 'Print help'
complete -c walnut -n "__fish_walnut_using_subcommand category; and __fish_seen_subcommand_from delete" -l db -d 'Path to a SQLite database file (defaults to walnut.db if persistent)' -r -F
complete -c walnut -n "__fish_walnut_using_subcommand category; and __fish_seen_subcommand_from delete" -l diesel -d 'Use the Diesel ORM backend instead of the default rusqlite backend' -r -F
complete -c walnut -n "__fish_walnut_using_subcommand category; and __fish_seen_subcommand_from delete" -l config -d 'Path to configuration TOML file (default: ~/.config/walnut/config.toml)' -r -F
complete -c walnut -n "__fish_walnut_using_subcommand category; and __fish_seen_subcommand_from delete" -s f -l force -d 'Force deletion without confirmation prompt'
complete -c walnut -n "__fish_walnut_using_subcommand category; and __fish_seen_subcommand_from delete" -l clean -d 'Start a clean personal database (seeds standard categories without demo transactions)'
complete -c walnut -n "__fish_walnut_using_subcommand category; and __fish_seen_subcommand_from delete" -s h -l help -d 'Print help'
complete -c walnut -n "__fish_walnut_using_subcommand category; and __fish_seen_subcommand_from learn" -s l -l limit -d 'Limit the number of top associations displayed' -r
complete -c walnut -n "__fish_walnut_using_subcommand category; and __fish_seen_subcommand_from learn" -l db -d 'Path to a SQLite database file (defaults to walnut.db if persistent)' -r -F
complete -c walnut -n "__fish_walnut_using_subcommand category; and __fish_seen_subcommand_from learn" -l diesel -d 'Use the Diesel ORM backend instead of the default rusqlite backend' -r -F
complete -c walnut -n "__fish_walnut_using_subcommand category; and __fish_seen_subcommand_from learn" -l config -d 'Path to configuration TOML file (default: ~/.config/walnut/config.toml)' -r -F
complete -c walnut -n "__fish_walnut_using_subcommand category; and __fish_seen_subcommand_from learn" -l clean -d 'Start a clean personal database (seeds standard categories without demo transactions)'
complete -c walnut -n "__fish_walnut_using_subcommand category; and __fish_seen_subcommand_from learn" -s h -l help -d 'Print help'
complete -c walnut -n "__fish_walnut_using_subcommand category; and __fish_seen_subcommand_from help" -f -a "list" -d 'List all categories with their flow, icon, and hierarchy'
complete -c walnut -n "__fish_walnut_using_subcommand category; and __fish_seen_subcommand_from help" -f -a "add" -d 'Add a new category (interactive prompt if flags omitted)'
complete -c walnut -n "__fish_walnut_using_subcommand category; and __fish_seen_subcommand_from help" -f -a "edit" -d 'Edit an existing category by ID or name'
complete -c walnut -n "__fish_walnut_using_subcommand category; and __fish_seen_subcommand_from help" -f -a "delete" -d 'Delete a category by ID or name'
complete -c walnut -n "__fish_walnut_using_subcommand category; and __fish_seen_subcommand_from help" -f -a "learn" -d 'Train auto-categorization associations from historical transactions'
complete -c walnut -n "__fish_walnut_using_subcommand category; and __fish_seen_subcommand_from help" -f -a "help" -d 'Print this message or the help of the given subcommand(s)'
complete -c walnut -n "__fish_walnut_using_subcommand analytics; and not __fish_seen_subcommand_from forecast runway subscriptions anomalies help" -l db -d 'Path to a SQLite database file (defaults to walnut.db if persistent)' -r -F
complete -c walnut -n "__fish_walnut_using_subcommand analytics; and not __fish_seen_subcommand_from forecast runway subscriptions anomalies help" -l diesel -d 'Use the Diesel ORM backend instead of the default rusqlite backend' -r -F
complete -c walnut -n "__fish_walnut_using_subcommand analytics; and not __fish_seen_subcommand_from forecast runway subscriptions anomalies help" -l config -d 'Path to configuration TOML file (default: ~/.config/walnut/config.toml)' -r -F
complete -c walnut -n "__fish_walnut_using_subcommand analytics; and not __fish_seen_subcommand_from forecast runway subscriptions anomalies help" -l clean -d 'Start a clean personal database (seeds standard categories without demo transactions)'
complete -c walnut -n "__fish_walnut_using_subcommand analytics; and not __fish_seen_subcommand_from forecast runway subscriptions anomalies help" -s h -l help -d 'Print help'
complete -c walnut -n "__fish_walnut_using_subcommand analytics; and not __fish_seen_subcommand_from forecast runway subscriptions anomalies help" -f -a "forecast" -d 'Project daily cash balances across 30, 60, or 90-day time horizons'
complete -c walnut -n "__fish_walnut_using_subcommand analytics; and not __fish_seen_subcommand_from forecast runway subscriptions anomalies help" -f -a "runway" -d 'Calculate net operational burn rate and runway days until cash depletion'
complete -c walnut -n "__fish_walnut_using_subcommand analytics; and not __fish_seen_subcommand_from forecast runway subscriptions anomalies help" -f -a "subscriptions" -d 'Audit repeating subscriptions, annualized burdens, and creeping price hikes'
complete -c walnut -n "__fish_walnut_using_subcommand analytics; and not __fish_seen_subcommand_from forecast runway subscriptions anomalies help" -f -a "anomalies" -d 'Detect statistical spending outliers and category transaction spikes'
complete -c walnut -n "__fish_walnut_using_subcommand analytics; and not __fish_seen_subcommand_from forecast runway subscriptions anomalies help" -f -a "help" -d 'Print this message or the help of the given subcommand(s)'
complete -c walnut -n "__fish_walnut_using_subcommand analytics; and __fish_seen_subcommand_from forecast" -s d -l horizon -d 'Forecast horizon in days (default: 90)' -r
complete -c walnut -n "__fish_walnut_using_subcommand analytics; and __fish_seen_subcommand_from forecast" -s a -l account -d 'Filter forecast to a specific account name or ID' -r
complete -c walnut -n "__fish_walnut_using_subcommand analytics; and __fish_seen_subcommand_from forecast" -l db -d 'Path to a SQLite database file (defaults to walnut.db if persistent)' -r -F
complete -c walnut -n "__fish_walnut_using_subcommand analytics; and __fish_seen_subcommand_from forecast" -l diesel -d 'Use the Diesel ORM backend instead of the default rusqlite backend' -r -F
complete -c walnut -n "__fish_walnut_using_subcommand analytics; and __fish_seen_subcommand_from forecast" -l config -d 'Path to configuration TOML file (default: ~/.config/walnut/config.toml)' -r -F
complete -c walnut -n "__fish_walnut_using_subcommand analytics; and __fish_seen_subcommand_from forecast" -l clean -d 'Start a clean personal database (seeds standard categories without demo transactions)'
complete -c walnut -n "__fish_walnut_using_subcommand analytics; and __fish_seen_subcommand_from forecast" -s h -l help -d 'Print help'
complete -c walnut -n "__fish_walnut_using_subcommand analytics; and __fish_seen_subcommand_from runway" -s l -l lookback -d 'Historical lookback window in days to measure burn velocity (default: 60)' -r
complete -c walnut -n "__fish_walnut_using_subcommand analytics; and __fish_seen_subcommand_from runway" -s b -l buffer -d 'Optional cash safety buffer (e.g. 1000.00) to keep as reserve' -r
complete -c walnut -n "__fish_walnut_using_subcommand analytics; and __fish_seen_subcommand_from runway" -l db -d 'Path to a SQLite database file (defaults to walnut.db if persistent)' -r -F
complete -c walnut -n "__fish_walnut_using_subcommand analytics; and __fish_seen_subcommand_from runway" -l diesel -d 'Use the Diesel ORM backend instead of the default rusqlite backend' -r -F
complete -c walnut -n "__fish_walnut_using_subcommand analytics; and __fish_seen_subcommand_from runway" -l config -d 'Path to configuration TOML file (default: ~/.config/walnut/config.toml)' -r -F
complete -c walnut -n "__fish_walnut_using_subcommand analytics; and __fish_seen_subcommand_from runway" -l clean -d 'Start a clean personal database (seeds standard categories without demo transactions)'
complete -c walnut -n "__fish_walnut_using_subcommand analytics; and __fish_seen_subcommand_from runway" -s h -l help -d 'Print help'
complete -c walnut -n "__fish_walnut_using_subcommand analytics; and __fish_seen_subcommand_from subscriptions" -l db -d 'Path to a SQLite database file (defaults to walnut.db if persistent)' -r -F
complete -c walnut -n "__fish_walnut_using_subcommand analytics; and __fish_seen_subcommand_from subscriptions" -l diesel -d 'Use the Diesel ORM backend instead of the default rusqlite backend' -r -F
complete -c walnut -n "__fish_walnut_using_subcommand analytics; and __fish_seen_subcommand_from subscriptions" -l config -d 'Path to configuration TOML file (default: ~/.config/walnut/config.toml)' -r -F
complete -c walnut -n "__fish_walnut_using_subcommand analytics; and __fish_seen_subcommand_from subscriptions" -l clean -d 'Start a clean personal database (seeds standard categories without demo transactions)'
complete -c walnut -n "__fish_walnut_using_subcommand analytics; and __fish_seen_subcommand_from subscriptions" -s h -l help -d 'Print help'
complete -c walnut -n "__fish_walnut_using_subcommand analytics; and __fish_seen_subcommand_from anomalies" -s t -l threshold -d 'Sensitivity threshold in standard deviations (Z-score, default: 2.5)' -r
complete -c walnut -n "__fish_walnut_using_subcommand analytics; and __fish_seen_subcommand_from anomalies" -l db -d 'Path to a SQLite database file (defaults to walnut.db if persistent)' -r -F
complete -c walnut -n "__fish_walnut_using_subcommand analytics; and __fish_seen_subcommand_from anomalies" -l diesel -d 'Use the Diesel ORM backend instead of the default rusqlite backend' -r -F
complete -c walnut -n "__fish_walnut_using_subcommand analytics; and __fish_seen_subcommand_from anomalies" -l config -d 'Path to configuration TOML file (default: ~/.config/walnut/config.toml)' -r -F
complete -c walnut -n "__fish_walnut_using_subcommand analytics; and __fish_seen_subcommand_from anomalies" -l clean -d 'Start a clean personal database (seeds standard categories without demo transactions)'
complete -c walnut -n "__fish_walnut_using_subcommand analytics; and __fish_seen_subcommand_from anomalies" -s h -l help -d 'Print help'
complete -c walnut -n "__fish_walnut_using_subcommand analytics; and __fish_seen_subcommand_from help" -f -a "forecast" -d 'Project daily cash balances across 30, 60, or 90-day time horizons'
complete -c walnut -n "__fish_walnut_using_subcommand analytics; and __fish_seen_subcommand_from help" -f -a "runway" -d 'Calculate net operational burn rate and runway days until cash depletion'
complete -c walnut -n "__fish_walnut_using_subcommand analytics; and __fish_seen_subcommand_from help" -f -a "subscriptions" -d 'Audit repeating subscriptions, annualized burdens, and creeping price hikes'
complete -c walnut -n "__fish_walnut_using_subcommand analytics; and __fish_seen_subcommand_from help" -f -a "anomalies" -d 'Detect statistical spending outliers and category transaction spikes'
complete -c walnut -n "__fish_walnut_using_subcommand analytics; and __fish_seen_subcommand_from help" -f -a "help" -d 'Print this message or the help of the given subcommand(s)'
complete -c walnut -n "__fish_walnut_using_subcommand budget; and not __fish_seen_subcommand_from list add edit delete help" -l db -d 'Path to a SQLite database file (defaults to walnut.db if persistent)' -r -F
complete -c walnut -n "__fish_walnut_using_subcommand budget; and not __fish_seen_subcommand_from list add edit delete help" -l diesel -d 'Use the Diesel ORM backend instead of the default rusqlite backend' -r -F
complete -c walnut -n "__fish_walnut_using_subcommand budget; and not __fish_seen_subcommand_from list add edit delete help" -l config -d 'Path to configuration TOML file (default: ~/.config/walnut/config.toml)' -r -F
complete -c walnut -n "__fish_walnut_using_subcommand budget; and not __fish_seen_subcommand_from list add edit delete help" -l clean -d 'Start a clean personal database (seeds standard categories without demo transactions)'
complete -c walnut -n "__fish_walnut_using_subcommand budget; and not __fish_seen_subcommand_from list add edit delete help" -s h -l help -d 'Print help'
complete -c walnut -n "__fish_walnut_using_subcommand budget; and not __fish_seen_subcommand_from list add edit delete help" -f -a "list" -d 'List all budgets with their current progress, spend, and limits'
complete -c walnut -n "__fish_walnut_using_subcommand budget; and not __fish_seen_subcommand_from list add edit delete help" -f -a "add" -d 'Add a new spending budget'
complete -c walnut -n "__fish_walnut_using_subcommand budget; and not __fish_seen_subcommand_from list add edit delete help" -f -a "edit" -d 'Edit an existing budget by ID or name'
complete -c walnut -n "__fish_walnut_using_subcommand budget; and not __fish_seen_subcommand_from list add edit delete help" -f -a "delete" -d 'Delete a budget by ID or name'
complete -c walnut -n "__fish_walnut_using_subcommand budget; and not __fish_seen_subcommand_from list add edit delete help" -f -a "help" -d 'Print this message or the help of the given subcommand(s)'
complete -c walnut -n "__fish_walnut_using_subcommand budget; and __fish_seen_subcommand_from list" -l db -d 'Path to a SQLite database file (defaults to walnut.db if persistent)' -r -F
complete -c walnut -n "__fish_walnut_using_subcommand budget; and __fish_seen_subcommand_from list" -l diesel -d 'Use the Diesel ORM backend instead of the default rusqlite backend' -r -F
complete -c walnut -n "__fish_walnut_using_subcommand budget; and __fish_seen_subcommand_from list" -l config -d 'Path to configuration TOML file (default: ~/.config/walnut/config.toml)' -r -F
complete -c walnut -n "__fish_walnut_using_subcommand budget; and __fish_seen_subcommand_from list" -l clean -d 'Start a clean personal database (seeds standard categories without demo transactions)'
complete -c walnut -n "__fish_walnut_using_subcommand budget; and __fish_seen_subcommand_from list" -s h -l help -d 'Print help'
complete -c walnut -n "__fish_walnut_using_subcommand budget; and __fish_seen_subcommand_from add" -s n -l name -d 'Budget name' -r
complete -c walnut -n "__fish_walnut_using_subcommand budget; and __fish_seen_subcommand_from add" -s l -l limit -d 'Limit amount (e.g. 500.00)' -r
complete -c walnut -n "__fish_walnut_using_subcommand budget; and __fish_seen_subcommand_from add" -s c -l currency -d 'Currency code (defaults to base currency)' -r
complete -c walnut -n "__fish_walnut_using_subcommand budget; and __fish_seen_subcommand_from add" -s p -l period -d 'Period: daily, weekly, monthly, yearly' -r -f -a "daily\t''
weekly\t''
monthly\t''
yearly\t''"
complete -c walnut -n "__fish_walnut_using_subcommand budget; and __fish_seen_subcommand_from add" -l db -d 'Path to a SQLite database file (defaults to walnut.db if persistent)' -r -F
complete -c walnut -n "__fish_walnut_using_subcommand budget; and __fish_seen_subcommand_from add" -l diesel -d 'Use the Diesel ORM backend instead of the default rusqlite backend' -r -F
complete -c walnut -n "__fish_walnut_using_subcommand budget; and __fish_seen_subcommand_from add" -l config -d 'Path to configuration TOML file (default: ~/.config/walnut/config.toml)' -r -F
complete -c walnut -n "__fish_walnut_using_subcommand budget; and __fish_seen_subcommand_from add" -l clean -d 'Start a clean personal database (seeds standard categories without demo transactions)'
complete -c walnut -n "__fish_walnut_using_subcommand budget; and __fish_seen_subcommand_from add" -s h -l help -d 'Print help'
complete -c walnut -n "__fish_walnut_using_subcommand budget; and __fish_seen_subcommand_from edit" -s n -l name -d 'New budget name' -r
complete -c walnut -n "__fish_walnut_using_subcommand budget; and __fish_seen_subcommand_from edit" -s l -l limit -d 'New limit amount' -r
complete -c walnut -n "__fish_walnut_using_subcommand budget; and __fish_seen_subcommand_from edit" -s p -l period -d 'New period' -r -f -a "daily\t''
weekly\t''
monthly\t''
yearly\t''"
complete -c walnut -n "__fish_walnut_using_subcommand budget; and __fish_seen_subcommand_from edit" -l db -d 'Path to a SQLite database file (defaults to walnut.db if persistent)' -r -F
complete -c walnut -n "__fish_walnut_using_subcommand budget; and __fish_seen_subcommand_from edit" -l diesel -d 'Use the Diesel ORM backend instead of the default rusqlite backend' -r -F
complete -c walnut -n "__fish_walnut_using_subcommand budget; and __fish_seen_subcommand_from edit" -l config -d 'Path to configuration TOML file (default: ~/.config/walnut/config.toml)' -r -F
complete -c walnut -n "__fish_walnut_using_subcommand budget; and __fish_seen_subcommand_from edit" -l clean -d 'Start a clean personal database (seeds standard categories without demo transactions)'
complete -c walnut -n "__fish_walnut_using_subcommand budget; and __fish_seen_subcommand_from edit" -s h -l help -d 'Print help'
complete -c walnut -n "__fish_walnut_using_subcommand budget; and __fish_seen_subcommand_from delete" -l db -d 'Path to a SQLite database file (defaults to walnut.db if persistent)' -r -F
complete -c walnut -n "__fish_walnut_using_subcommand budget; and __fish_seen_subcommand_from delete" -l diesel -d 'Use the Diesel ORM backend instead of the default rusqlite backend' -r -F
complete -c walnut -n "__fish_walnut_using_subcommand budget; and __fish_seen_subcommand_from delete" -l config -d 'Path to configuration TOML file (default: ~/.config/walnut/config.toml)' -r -F
complete -c walnut -n "__fish_walnut_using_subcommand budget; and __fish_seen_subcommand_from delete" -l clean -d 'Start a clean personal database (seeds standard categories without demo transactions)'
complete -c walnut -n "__fish_walnut_using_subcommand budget; and __fish_seen_subcommand_from delete" -s h -l help -d 'Print help'
complete -c walnut -n "__fish_walnut_using_subcommand budget; and __fish_seen_subcommand_from help" -f -a "list" -d 'List all budgets with their current progress, spend, and limits'
complete -c walnut -n "__fish_walnut_using_subcommand budget; and __fish_seen_subcommand_from help" -f -a "add" -d 'Add a new spending budget'
complete -c walnut -n "__fish_walnut_using_subcommand budget; and __fish_seen_subcommand_from help" -f -a "edit" -d 'Edit an existing budget by ID or name'
complete -c walnut -n "__fish_walnut_using_subcommand budget; and __fish_seen_subcommand_from help" -f -a "delete" -d 'Delete a budget by ID or name'
complete -c walnut -n "__fish_walnut_using_subcommand budget; and __fish_seen_subcommand_from help" -f -a "help" -d 'Print this message or the help of the given subcommand(s)'
complete -c walnut -n "__fish_walnut_using_subcommand goal; and not __fish_seen_subcommand_from list add edit delete help" -l db -d 'Path to a SQLite database file (defaults to walnut.db if persistent)' -r -F
complete -c walnut -n "__fish_walnut_using_subcommand goal; and not __fish_seen_subcommand_from list add edit delete help" -l diesel -d 'Use the Diesel ORM backend instead of the default rusqlite backend' -r -F
complete -c walnut -n "__fish_walnut_using_subcommand goal; and not __fish_seen_subcommand_from list add edit delete help" -l config -d 'Path to configuration TOML file (default: ~/.config/walnut/config.toml)' -r -F
complete -c walnut -n "__fish_walnut_using_subcommand goal; and not __fish_seen_subcommand_from list add edit delete help" -l clean -d 'Start a clean personal database (seeds standard categories without demo transactions)'
complete -c walnut -n "__fish_walnut_using_subcommand goal; and not __fish_seen_subcommand_from list add edit delete help" -s h -l help -d 'Print help'
complete -c walnut -n "__fish_walnut_using_subcommand goal; and not __fish_seen_subcommand_from list add edit delete help" -f -a "list" -d 'List all savings, spending, or loan goals'
complete -c walnut -n "__fish_walnut_using_subcommand goal; and not __fish_seen_subcommand_from list add edit delete help" -f -a "add" -d 'Add a new goal'
complete -c walnut -n "__fish_walnut_using_subcommand goal; and not __fish_seen_subcommand_from list add edit delete help" -f -a "edit" -d 'Edit an existing goal by ID or name'
complete -c walnut -n "__fish_walnut_using_subcommand goal; and not __fish_seen_subcommand_from list add edit delete help" -f -a "delete" -d 'Delete a goal by ID or name'
complete -c walnut -n "__fish_walnut_using_subcommand goal; and not __fish_seen_subcommand_from list add edit delete help" -f -a "help" -d 'Print this message or the help of the given subcommand(s)'
complete -c walnut -n "__fish_walnut_using_subcommand goal; and __fish_seen_subcommand_from list" -l db -d 'Path to a SQLite database file (defaults to walnut.db if persistent)' -r -F
complete -c walnut -n "__fish_walnut_using_subcommand goal; and __fish_seen_subcommand_from list" -l diesel -d 'Use the Diesel ORM backend instead of the default rusqlite backend' -r -F
complete -c walnut -n "__fish_walnut_using_subcommand goal; and __fish_seen_subcommand_from list" -l config -d 'Path to configuration TOML file (default: ~/.config/walnut/config.toml)' -r -F
complete -c walnut -n "__fish_walnut_using_subcommand goal; and __fish_seen_subcommand_from list" -l clean -d 'Start a clean personal database (seeds standard categories without demo transactions)'
complete -c walnut -n "__fish_walnut_using_subcommand goal; and __fish_seen_subcommand_from list" -s h -l help -d 'Print help'
complete -c walnut -n "__fish_walnut_using_subcommand goal; and __fish_seen_subcommand_from add" -s n -l name -d 'Goal name' -r
complete -c walnut -n "__fish_walnut_using_subcommand goal; and __fish_seen_subcommand_from add" -s t -l target -d 'Target amount (e.g. 5000.00)' -r
complete -c walnut -n "__fish_walnut_using_subcommand goal; and __fish_seen_subcommand_from add" -s c -l currency -d 'Currency code (defaults to base currency)' -r
complete -c walnut -n "__fish_walnut_using_subcommand goal; and __fish_seen_subcommand_from add" -s k -l kind -d 'Goal kind: saving, spending, loan' -r -f -a "saving\t''
spending\t''
loan\t''"
complete -c walnut -n "__fish_walnut_using_subcommand goal; and __fish_seen_subcommand_from add" -s d -l deadline -d 'Optional deadline date (YYYY-MM-DD)' -r
complete -c walnut -n "__fish_walnut_using_subcommand goal; and __fish_seen_subcommand_from add" -l db -d 'Path to a SQLite database file (defaults to walnut.db if persistent)' -r -F
complete -c walnut -n "__fish_walnut_using_subcommand goal; and __fish_seen_subcommand_from add" -l diesel -d 'Use the Diesel ORM backend instead of the default rusqlite backend' -r -F
complete -c walnut -n "__fish_walnut_using_subcommand goal; and __fish_seen_subcommand_from add" -l config -d 'Path to configuration TOML file (default: ~/.config/walnut/config.toml)' -r -F
complete -c walnut -n "__fish_walnut_using_subcommand goal; and __fish_seen_subcommand_from add" -l clean -d 'Start a clean personal database (seeds standard categories without demo transactions)'
complete -c walnut -n "__fish_walnut_using_subcommand goal; and __fish_seen_subcommand_from add" -s h -l help -d 'Print help'
complete -c walnut -n "__fish_walnut_using_subcommand goal; and __fish_seen_subcommand_from edit" -s n -l name -d 'New goal name' -r
complete -c walnut -n "__fish_walnut_using_subcommand goal; and __fish_seen_subcommand_from edit" -s t -l target -d 'New target amount' -r
complete -c walnut -n "__fish_walnut_using_subcommand goal; and __fish_seen_subcommand_from edit" -s k -l kind -d 'Change goal kind' -r -f -a "saving\t''
spending\t''
loan\t''"
complete -c walnut -n "__fish_walnut_using_subcommand goal; and __fish_seen_subcommand_from edit" -s d -l deadline -d 'Change deadline (YYYY-MM-DD, or "none" to clear)' -r
complete -c walnut -n "__fish_walnut_using_subcommand goal; and __fish_seen_subcommand_from edit" -l db -d 'Path to a SQLite database file (defaults to walnut.db if persistent)' -r -F
complete -c walnut -n "__fish_walnut_using_subcommand goal; and __fish_seen_subcommand_from edit" -l diesel -d 'Use the Diesel ORM backend instead of the default rusqlite backend' -r -F
complete -c walnut -n "__fish_walnut_using_subcommand goal; and __fish_seen_subcommand_from edit" -l config -d 'Path to configuration TOML file (default: ~/.config/walnut/config.toml)' -r -F
complete -c walnut -n "__fish_walnut_using_subcommand goal; and __fish_seen_subcommand_from edit" -l clean -d 'Start a clean personal database (seeds standard categories without demo transactions)'
complete -c walnut -n "__fish_walnut_using_subcommand goal; and __fish_seen_subcommand_from edit" -s h -l help -d 'Print help'
complete -c walnut -n "__fish_walnut_using_subcommand goal; and __fish_seen_subcommand_from delete" -l db -d 'Path to a SQLite database file (defaults to walnut.db if persistent)' -r -F
complete -c walnut -n "__fish_walnut_using_subcommand goal; and __fish_seen_subcommand_from delete" -l diesel -d 'Use the Diesel ORM backend instead of the default rusqlite backend' -r -F
complete -c walnut -n "__fish_walnut_using_subcommand goal; and __fish_seen_subcommand_from delete" -l config -d 'Path to configuration TOML file (default: ~/.config/walnut/config.toml)' -r -F
complete -c walnut -n "__fish_walnut_using_subcommand goal; and __fish_seen_subcommand_from delete" -l clean -d 'Start a clean personal database (seeds standard categories without demo transactions)'
complete -c walnut -n "__fish_walnut_using_subcommand goal; and __fish_seen_subcommand_from delete" -s h -l help -d 'Print help'
complete -c walnut -n "__fish_walnut_using_subcommand goal; and __fish_seen_subcommand_from help" -f -a "list" -d 'List all savings, spending, or loan goals'
complete -c walnut -n "__fish_walnut_using_subcommand goal; and __fish_seen_subcommand_from help" -f -a "add" -d 'Add a new goal'
complete -c walnut -n "__fish_walnut_using_subcommand goal; and __fish_seen_subcommand_from help" -f -a "edit" -d 'Edit an existing goal by ID or name'
complete -c walnut -n "__fish_walnut_using_subcommand goal; and __fish_seen_subcommand_from help" -f -a "delete" -d 'Delete a goal by ID or name'
complete -c walnut -n "__fish_walnut_using_subcommand goal; and __fish_seen_subcommand_from help" -f -a "help" -d 'Print this message or the help of the given subcommand(s)'
complete -c walnut -n "__fish_walnut_using_subcommand transfer" -s f -l from -d 'Source account (name or ID)' -r
complete -c walnut -n "__fish_walnut_using_subcommand transfer" -s t -l to -d 'Destination account (name or ID)' -r
complete -c walnut -n "__fish_walnut_using_subcommand transfer" -s a -l amount -d 'Amount to transfer (e.g. 250.00)' -r
complete -c walnut -n "__fish_walnut_using_subcommand transfer" -s d -l date -d 'Date in YYYY-MM-DD format (defaults to today)' -r
complete -c walnut -n "__fish_walnut_using_subcommand transfer" -l title -d 'Custom title for the transfer (default: "Transfer to <TO_ACCOUNT>")' -r
complete -c walnut -n "__fish_walnut_using_subcommand transfer" -s n -l note -d 'Optional note or description' -r
complete -c walnut -n "__fish_walnut_using_subcommand transfer" -l fee -d 'Optional transfer fee charged to the source account (e.g. 15.00)' -r
complete -c walnut -n "__fish_walnut_using_subcommand transfer" -l fee-category -d 'Expense category for the fee (defaults to the first expense category)' -r
complete -c walnut -n "__fish_walnut_using_subcommand transfer" -l db -d 'Path to a SQLite database file (defaults to walnut.db if persistent)' -r -F
complete -c walnut -n "__fish_walnut_using_subcommand transfer" -l diesel -d 'Use the Diesel ORM backend instead of the default rusqlite backend' -r -F
complete -c walnut -n "__fish_walnut_using_subcommand transfer" -l config -d 'Path to configuration TOML file (default: ~/.config/walnut/config.toml)' -r -F
complete -c walnut -n "__fish_walnut_using_subcommand transfer" -l clean -d 'Start a clean personal database (seeds standard categories without demo transactions)'
complete -c walnut -n "__fish_walnut_using_subcommand transfer" -s h -l help -d 'Print help'
complete -c walnut -n "__fish_walnut_using_subcommand theme; and not __fish_seen_subcommand_from list install set help" -l db -d 'Path to a SQLite database file (defaults to walnut.db if persistent)' -r -F
complete -c walnut -n "__fish_walnut_using_subcommand theme; and not __fish_seen_subcommand_from list install set help" -l diesel -d 'Use the Diesel ORM backend instead of the default rusqlite backend' -r -F
complete -c walnut -n "__fish_walnut_using_subcommand theme; and not __fish_seen_subcommand_from list install set help" -l config -d 'Path to configuration TOML file (default: ~/.config/walnut/config.toml)' -r -F
complete -c walnut -n "__fish_walnut_using_subcommand theme; and not __fish_seen_subcommand_from list install set help" -l clean -d 'Start a clean personal database (seeds standard categories without demo transactions)'
complete -c walnut -n "__fish_walnut_using_subcommand theme; and not __fish_seen_subcommand_from list install set help" -s h -l help -d 'Print help'
complete -c walnut -n "__fish_walnut_using_subcommand theme; and not __fish_seen_subcommand_from list install set help" -f -a "list" -d 'List all discovered themes and theme file paths'
complete -c walnut -n "__fish_walnut_using_subcommand theme; and not __fish_seen_subcommand_from list install set help" -f -a "install" -d 'Install all default theme TOML files to ~/.config/walnut/themes/'
complete -c walnut -n "__fish_walnut_using_subcommand theme; and not __fish_seen_subcommand_from list install set help" -f -a "set" -d 'Set the active theme in configuration'
complete -c walnut -n "__fish_walnut_using_subcommand theme; and not __fish_seen_subcommand_from list install set help" -f -a "help" -d 'Print this message or the help of the given subcommand(s)'
complete -c walnut -n "__fish_walnut_using_subcommand theme; and __fish_seen_subcommand_from list" -l db -d 'Path to a SQLite database file (defaults to walnut.db if persistent)' -r -F
complete -c walnut -n "__fish_walnut_using_subcommand theme; and __fish_seen_subcommand_from list" -l diesel -d 'Use the Diesel ORM backend instead of the default rusqlite backend' -r -F
complete -c walnut -n "__fish_walnut_using_subcommand theme; and __fish_seen_subcommand_from list" -l config -d 'Path to configuration TOML file (default: ~/.config/walnut/config.toml)' -r -F
complete -c walnut -n "__fish_walnut_using_subcommand theme; and __fish_seen_subcommand_from list" -l clean -d 'Start a clean personal database (seeds standard categories without demo transactions)'
complete -c walnut -n "__fish_walnut_using_subcommand theme; and __fish_seen_subcommand_from list" -s h -l help -d 'Print help'
complete -c walnut -n "__fish_walnut_using_subcommand theme; and __fish_seen_subcommand_from install" -l db -d 'Path to a SQLite database file (defaults to walnut.db if persistent)' -r -F
complete -c walnut -n "__fish_walnut_using_subcommand theme; and __fish_seen_subcommand_from install" -l diesel -d 'Use the Diesel ORM backend instead of the default rusqlite backend' -r -F
complete -c walnut -n "__fish_walnut_using_subcommand theme; and __fish_seen_subcommand_from install" -l config -d 'Path to configuration TOML file (default: ~/.config/walnut/config.toml)' -r -F
complete -c walnut -n "__fish_walnut_using_subcommand theme; and __fish_seen_subcommand_from install" -l clean -d 'Start a clean personal database (seeds standard categories without demo transactions)'
complete -c walnut -n "__fish_walnut_using_subcommand theme; and __fish_seen_subcommand_from install" -s h -l help -d 'Print help'
complete -c walnut -n "__fish_walnut_using_subcommand theme; and __fish_seen_subcommand_from set" -l db -d 'Path to a SQLite database file (defaults to walnut.db if persistent)' -r -F
complete -c walnut -n "__fish_walnut_using_subcommand theme; and __fish_seen_subcommand_from set" -l diesel -d 'Use the Diesel ORM backend instead of the default rusqlite backend' -r -F
complete -c walnut -n "__fish_walnut_using_subcommand theme; and __fish_seen_subcommand_from set" -l config -d 'Path to configuration TOML file (default: ~/.config/walnut/config.toml)' -r -F
complete -c walnut -n "__fish_walnut_using_subcommand theme; and __fish_seen_subcommand_from set" -l clean -d 'Start a clean personal database (seeds standard categories without demo transactions)'
complete -c walnut -n "__fish_walnut_using_subcommand theme; and __fish_seen_subcommand_from set" -s h -l help -d 'Print help'
complete -c walnut -n "__fish_walnut_using_subcommand theme; and __fish_seen_subcommand_from help" -f -a "list" -d 'List all discovered themes and theme file paths'
complete -c walnut -n "__fish_walnut_using_subcommand theme; and __fish_seen_subcommand_from help" -f -a "install" -d 'Install all default theme TOML files to ~/.config/walnut/themes/'
complete -c walnut -n "__fish_walnut_using_subcommand theme; and __fish_seen_subcommand_from help" -f -a "set" -d 'Set the active theme in configuration'
complete -c walnut -n "__fish_walnut_using_subcommand theme; and __fish_seen_subcommand_from help" -f -a "help" -d 'Print this message or the help of the given subcommand(s)'
complete -c walnut -n "__fish_walnut_using_subcommand settings" -s s -l set -d 'Set a setting property directly (e.g. --set theme=catppuccin-mocha)' -r
complete -c walnut -n "__fish_walnut_using_subcommand settings" -s g -l get -d 'Get a setting property (e.g. --get theme)' -r
complete -c walnut -n "__fish_walnut_using_subcommand settings" -l db -d 'Path to a SQLite database file (defaults to walnut.db if persistent)' -r -F
complete -c walnut -n "__fish_walnut_using_subcommand settings" -l diesel -d 'Use the Diesel ORM backend instead of the default rusqlite backend' -r -F
complete -c walnut -n "__fish_walnut_using_subcommand settings" -l config -d 'Path to configuration TOML file (default: ~/.config/walnut/config.toml)' -r -F
complete -c walnut -n "__fish_walnut_using_subcommand settings" -s p -l print -d 'Non-interactive dump of all current settings to terminal'
complete -c walnut -n "__fish_walnut_using_subcommand settings" -l clean -d 'Start a clean personal database (seeds standard categories without demo transactions)'
complete -c walnut -n "__fish_walnut_using_subcommand settings" -s h -l help -d 'Print help'
complete -c walnut -n "__fish_walnut_using_subcommand recurring; and not __fish_seen_subcommand_from list add edit materialize skip postpone help" -l db -d 'Path to a SQLite database file (defaults to walnut.db if persistent)' -r -F
complete -c walnut -n "__fish_walnut_using_subcommand recurring; and not __fish_seen_subcommand_from list add edit materialize skip postpone help" -l diesel -d 'Use the Diesel ORM backend instead of the default rusqlite backend' -r -F
complete -c walnut -n "__fish_walnut_using_subcommand recurring; and not __fish_seen_subcommand_from list add edit materialize skip postpone help" -l config -d 'Path to configuration TOML file (default: ~/.config/walnut/config.toml)' -r -F
complete -c walnut -n "__fish_walnut_using_subcommand recurring; and not __fish_seen_subcommand_from list add edit materialize skip postpone help" -l clean -d 'Start a clean personal database (seeds standard categories without demo transactions)'
complete -c walnut -n "__fish_walnut_using_subcommand recurring; and not __fish_seen_subcommand_from list add edit materialize skip postpone help" -s h -l help -d 'Print help'
complete -c walnut -n "__fish_walnut_using_subcommand recurring; and not __fish_seen_subcommand_from list add edit materialize skip postpone help" -f -a "list" -d 'List all recurring schedules and active subscriptions'
complete -c walnut -n "__fish_walnut_using_subcommand recurring; and not __fish_seen_subcommand_from list add edit materialize skip postpone help" -f -a "add" -d 'Add a new recurring transaction schedule'
complete -c walnut -n "__fish_walnut_using_subcommand recurring; and not __fish_seen_subcommand_from list add edit materialize skip postpone help" -f -a "edit" -d 'Edit an existing recurring schedule (preserves previous occurrences)'
complete -c walnut -n "__fish_walnut_using_subcommand recurring; and not __fish_seen_subcommand_from list add edit materialize skip postpone help" -f -a "materialize" -d 'Materialize due recurring transactions up to a given date'
complete -c walnut -n "__fish_walnut_using_subcommand recurring; and not __fish_seen_subcommand_from list add edit materialize skip postpone help" -f -a "skip" -d 'Skip one scheduled date without shifting the recurrence anchor'
complete -c walnut -n "__fish_walnut_using_subcommand recurring; and not __fish_seen_subcommand_from list add edit materialize skip postpone help" -f -a "postpone" -d 'Postpone one scheduled date while keeping the recurrence anchor unchanged'
complete -c walnut -n "__fish_walnut_using_subcommand recurring; and not __fish_seen_subcommand_from list add edit materialize skip postpone help" -f -a "help" -d 'Print this message or the help of the given subcommand(s)'
complete -c walnut -n "__fish_walnut_using_subcommand recurring; and __fish_seen_subcommand_from list" -l db -d 'Path to a SQLite database file (defaults to walnut.db if persistent)' -r -F
complete -c walnut -n "__fish_walnut_using_subcommand recurring; and __fish_seen_subcommand_from list" -l diesel -d 'Use the Diesel ORM backend instead of the default rusqlite backend' -r -F
complete -c walnut -n "__fish_walnut_using_subcommand recurring; and __fish_seen_subcommand_from list" -l config -d 'Path to configuration TOML file (default: ~/.config/walnut/config.toml)' -r -F
complete -c walnut -n "__fish_walnut_using_subcommand recurring; and __fish_seen_subcommand_from list" -l clean -d 'Start a clean personal database (seeds standard categories without demo transactions)'
complete -c walnut -n "__fish_walnut_using_subcommand recurring; and __fish_seen_subcommand_from list" -s h -l help -d 'Print help'
complete -c walnut -n "__fish_walnut_using_subcommand recurring; and __fish_seen_subcommand_from add" -s a -l account -d 'Account name or ID' -r
complete -c walnut -n "__fish_walnut_using_subcommand recurring; and __fish_seen_subcommand_from add" -s c -l category -d 'Category name or ID' -r
complete -c walnut -n "__fish_walnut_using_subcommand recurring; and __fish_seen_subcommand_from add" -s d -l date -d 'Start date in YYYY-MM-DD format (defaults to today)' -r
complete -c walnut -n "__fish_walnut_using_subcommand recurring; and __fish_seen_subcommand_from add" -s r -l repeat -d 'Repeat frequency: monthly, bi-weekly, weekly, quarterly, yearly, daily (default: monthly)' -r
complete -c walnut -n "__fish_walnut_using_subcommand recurring; and __fish_seen_subcommand_from add" -s n -l note -d 'Optional note or description' -r
complete -c walnut -n "__fish_walnut_using_subcommand recurring; and __fish_seen_subcommand_from add" -l end -d 'Optional end date in YYYY-MM-DD format' -r
complete -c walnut -n "__fish_walnut_using_subcommand recurring; and __fish_seen_subcommand_from add" -l count -d 'Optional fixed installment count (e.g. 24 for 24 payments)' -r
complete -c walnut -n "__fish_walnut_using_subcommand recurring; and __fish_seen_subcommand_from add" -l db -d 'Path to a SQLite database file (defaults to walnut.db if persistent)' -r -F
complete -c walnut -n "__fish_walnut_using_subcommand recurring; and __fish_seen_subcommand_from add" -l diesel -d 'Use the Diesel ORM backend instead of the default rusqlite backend' -r -F
complete -c walnut -n "__fish_walnut_using_subcommand recurring; and __fish_seen_subcommand_from add" -l config -d 'Path to configuration TOML file (default: ~/.config/walnut/config.toml)' -r -F
complete -c walnut -n "__fish_walnut_using_subcommand recurring; and __fish_seen_subcommand_from add" -l clean -d 'Start a clean personal database (seeds standard categories without demo transactions)'
complete -c walnut -n "__fish_walnut_using_subcommand recurring; and __fish_seen_subcommand_from add" -s h -l help -d 'Print help'
complete -c walnut -n "__fish_walnut_using_subcommand recurring; and __fish_seen_subcommand_from edit" -s a -l amount -d 'New amount (e.g. -1250.00)' -r
complete -c walnut -n "__fish_walnut_using_subcommand recurring; and __fish_seen_subcommand_from edit" -s d -l date -d 'Effective date from which this change applies (YYYY-MM-DD). Prior occurrences are preserved' -r
complete -c walnut -n "__fish_walnut_using_subcommand recurring; and __fish_seen_subcommand_from edit" -s r -l repeat -d 'New repeat frequency: monthly, bi-weekly, weekly, quarterly, yearly, daily, one-off' -r
complete -c walnut -n "__fish_walnut_using_subcommand recurring; and __fish_seen_subcommand_from edit" -s t -l title -d 'New title' -r
complete -c walnut -n "__fish_walnut_using_subcommand recurring; and __fish_seen_subcommand_from edit" -s n -l note -d 'New note' -r
complete -c walnut -n "__fish_walnut_using_subcommand recurring; and __fish_seen_subcommand_from edit" -l end -d 'New end date in YYYY-MM-DD format' -r
complete -c walnut -n "__fish_walnut_using_subcommand recurring; and __fish_seen_subcommand_from edit" -l count -d 'Set fixed installment count (e.g. 24)' -r
complete -c walnut -n "__fish_walnut_using_subcommand recurring; and __fish_seen_subcommand_from edit" -l db -d 'Path to a SQLite database file (defaults to walnut.db if persistent)' -r -F
complete -c walnut -n "__fish_walnut_using_subcommand recurring; and __fish_seen_subcommand_from edit" -l diesel -d 'Use the Diesel ORM backend instead of the default rusqlite backend' -r -F
complete -c walnut -n "__fish_walnut_using_subcommand recurring; and __fish_seen_subcommand_from edit" -l config -d 'Path to configuration TOML file (default: ~/.config/walnut/config.toml)' -r -F
complete -c walnut -n "__fish_walnut_using_subcommand recurring; and __fish_seen_subcommand_from edit" -l clear-end -d 'Clear the end date, making schedule ongoing indefinitely'
complete -c walnut -n "__fish_walnut_using_subcommand recurring; and __fish_seen_subcommand_from edit" -l clean -d 'Start a clean personal database (seeds standard categories without demo transactions)'
complete -c walnut -n "__fish_walnut_using_subcommand recurring; and __fish_seen_subcommand_from edit" -s h -l help -d 'Print help'
complete -c walnut -n "__fish_walnut_using_subcommand recurring; and __fish_seen_subcommand_from materialize" -s u -l until -d 'Materialize due occurrences up to this date (YYYY-MM-DD, defaults to today)' -r
complete -c walnut -n "__fish_walnut_using_subcommand recurring; and __fish_seen_subcommand_from materialize" -l db -d 'Path to a SQLite database file (defaults to walnut.db if persistent)' -r -F
complete -c walnut -n "__fish_walnut_using_subcommand recurring; and __fish_seen_subcommand_from materialize" -l diesel -d 'Use the Diesel ORM backend instead of the default rusqlite backend' -r -F
complete -c walnut -n "__fish_walnut_using_subcommand recurring; and __fish_seen_subcommand_from materialize" -l config -d 'Path to configuration TOML file (default: ~/.config/walnut/config.toml)' -r -F
complete -c walnut -n "__fish_walnut_using_subcommand recurring; and __fish_seen_subcommand_from materialize" -l clean -d 'Start a clean personal database (seeds standard categories without demo transactions)'
complete -c walnut -n "__fish_walnut_using_subcommand recurring; and __fish_seen_subcommand_from materialize" -s h -l help -d 'Print help'
complete -c walnut -n "__fish_walnut_using_subcommand recurring; and __fish_seen_subcommand_from skip" -s d -l date -d 'Scheduled date to skip (YYYY-MM-DD)' -r
complete -c walnut -n "__fish_walnut_using_subcommand recurring; and __fish_seen_subcommand_from skip" -l db -d 'Path to a SQLite database file (defaults to walnut.db if persistent)' -r -F
complete -c walnut -n "__fish_walnut_using_subcommand recurring; and __fish_seen_subcommand_from skip" -l diesel -d 'Use the Diesel ORM backend instead of the default rusqlite backend' -r -F
complete -c walnut -n "__fish_walnut_using_subcommand recurring; and __fish_seen_subcommand_from skip" -l config -d 'Path to configuration TOML file (default: ~/.config/walnut/config.toml)' -r -F
complete -c walnut -n "__fish_walnut_using_subcommand recurring; and __fish_seen_subcommand_from skip" -l clean -d 'Start a clean personal database (seeds standard categories without demo transactions)'
complete -c walnut -n "__fish_walnut_using_subcommand recurring; and __fish_seen_subcommand_from skip" -s h -l help -d 'Print help'
complete -c walnut -n "__fish_walnut_using_subcommand recurring; and __fish_seen_subcommand_from postpone" -s d -l date -d 'Scheduled date to move (YYYY-MM-DD)' -r
complete -c walnut -n "__fish_walnut_using_subcommand recurring; and __fish_seen_subcommand_from postpone" -l to -d 'New date for this occurrence (YYYY-MM-DD)' -r
complete -c walnut -n "__fish_walnut_using_subcommand recurring; and __fish_seen_subcommand_from postpone" -l db -d 'Path to a SQLite database file (defaults to walnut.db if persistent)' -r -F
complete -c walnut -n "__fish_walnut_using_subcommand recurring; and __fish_seen_subcommand_from postpone" -l diesel -d 'Use the Diesel ORM backend instead of the default rusqlite backend' -r -F
complete -c walnut -n "__fish_walnut_using_subcommand recurring; and __fish_seen_subcommand_from postpone" -l config -d 'Path to configuration TOML file (default: ~/.config/walnut/config.toml)' -r -F
complete -c walnut -n "__fish_walnut_using_subcommand recurring; and __fish_seen_subcommand_from postpone" -l clean -d 'Start a clean personal database (seeds standard categories without demo transactions)'
complete -c walnut -n "__fish_walnut_using_subcommand recurring; and __fish_seen_subcommand_from postpone" -s h -l help -d 'Print help'
complete -c walnut -n "__fish_walnut_using_subcommand recurring; and __fish_seen_subcommand_from help" -f -a "list" -d 'List all recurring schedules and active subscriptions'
complete -c walnut -n "__fish_walnut_using_subcommand recurring; and __fish_seen_subcommand_from help" -f -a "add" -d 'Add a new recurring transaction schedule'
complete -c walnut -n "__fish_walnut_using_subcommand recurring; and __fish_seen_subcommand_from help" -f -a "edit" -d 'Edit an existing recurring schedule (preserves previous occurrences)'
complete -c walnut -n "__fish_walnut_using_subcommand recurring; and __fish_seen_subcommand_from help" -f -a "materialize" -d 'Materialize due recurring transactions up to a given date'
complete -c walnut -n "__fish_walnut_using_subcommand recurring; and __fish_seen_subcommand_from help" -f -a "skip" -d 'Skip one scheduled date without shifting the recurrence anchor'
complete -c walnut -n "__fish_walnut_using_subcommand recurring; and __fish_seen_subcommand_from help" -f -a "postpone" -d 'Postpone one scheduled date while keeping the recurrence anchor unchanged'
complete -c walnut -n "__fish_walnut_using_subcommand recurring; and __fish_seen_subcommand_from help" -f -a "help" -d 'Print this message or the help of the given subcommand(s)'
complete -c walnut -n "__fish_walnut_using_subcommand web" -l port -d 'Port for the browser development server' -r
complete -c walnut -n "__fish_walnut_using_subcommand web" -l api-port -d 'Port for the local Walnut API server' -r
complete -c walnut -n "__fish_walnut_using_subcommand web" -l db -d 'Path to a SQLite database file (defaults to walnut.db if persistent)' -r -F
complete -c walnut -n "__fish_walnut_using_subcommand web" -l diesel -d 'Use the Diesel ORM backend instead of the default rusqlite backend' -r -F
complete -c walnut -n "__fish_walnut_using_subcommand web" -l config -d 'Path to configuration TOML file (default: ~/.config/walnut/config.toml)' -r -F
complete -c walnut -n "__fish_walnut_using_subcommand web" -l clean -d 'Start a clean personal database (seeds standard categories without demo transactions)'
complete -c walnut -n "__fish_walnut_using_subcommand web" -s h -l help -d 'Print help'
complete -c walnut -n "__fish_walnut_using_subcommand help; and not __fish_seen_subcommand_from add export import backup search summary config completions setup doctor vacuum account category analytics budget goal transfer theme settings recurring web help" -f -a "add" -d 'Quickly record a new transaction without launching the full TUI'
complete -c walnut -n "__fish_walnut_using_subcommand help; and not __fish_seen_subcommand_from add export import backup search summary config completions setup doctor vacuum account category analytics budget goal transfer theme settings recurring web help" -f -a "export" -d 'Export transactions matching optional filters to CSV or JSON'
complete -c walnut -n "__fish_walnut_using_subcommand help; and not __fish_seen_subcommand_from add export import backup search summary config completions setup doctor vacuum account category analytics budget goal transfer theme settings recurring web help" -f -a "import" -d 'Import transactions from CSV/JSON or core data from a Cashew SQLite backup'
complete -c walnut -n "__fish_walnut_using_subcommand help; and not __fish_seen_subcommand_from add export import backup search summary config completions setup doctor vacuum account category analytics budget goal transfer theme settings recurring web help" -f -a "backup" -d 'Create an atomic live backup of the SQLite database'
complete -c walnut -n "__fish_walnut_using_subcommand help; and not __fish_seen_subcommand_from add export import backup search summary config completions setup doctor vacuum account category analytics budget goal transfer theme settings recurring web help" -f -a "search" -d 'Search transactions using full-text search (SQLite FTS5)'
complete -c walnut -n "__fish_walnut_using_subcommand help; and not __fish_seen_subcommand_from add export import backup search summary config completions setup doctor vacuum account category analytics budget goal transfer theme settings recurring web help" -f -a "summary" -d 'Print financial summary: net worth, account balances, and recent cashflow'
complete -c walnut -n "__fish_walnut_using_subcommand help; and not __fish_seen_subcommand_from add export import backup search summary config completions setup doctor vacuum account category analytics budget goal transfer theme settings recurring web help" -f -a "config" -d 'Manage user configuration and customizations (get, set, list)'
complete -c walnut -n "__fish_walnut_using_subcommand help; and not __fish_seen_subcommand_from add export import backup search summary config completions setup doctor vacuum account category analytics budget goal transfer theme settings recurring web help" -f -a "completions" -d 'Generate shell autocompletion script for zsh, bash, fish, or powershell'
complete -c walnut -n "__fish_walnut_using_subcommand help; and not __fish_seen_subcommand_from add export import backup search summary config completions setup doctor vacuum account category analytics budget goal transfer theme settings recurring web help" -f -a "setup" -d 'Run the interactive onboarding and setup wizard'
complete -c walnut -n "__fish_walnut_using_subcommand help; and not __fish_seen_subcommand_from add export import backup search summary config completions setup doctor vacuum account category analytics budget goal transfer theme settings recurring web help" -f -a "doctor" -d 'Check SQLite database health, foreign-key constraints, and rebuild FTS5 search index'
complete -c walnut -n "__fish_walnut_using_subcommand help; and not __fish_seen_subcommand_from add export import backup search summary config completions setup doctor vacuum account category analytics budget goal transfer theme settings recurring web help" -f -a "vacuum" -d 'Optimize SQLite storage, shrink file size, and defragment database'
complete -c walnut -n "__fish_walnut_using_subcommand help; and not __fish_seen_subcommand_from add export import backup search summary config completions setup doctor vacuum account category analytics budget goal transfer theme settings recurring web help" -f -a "account" -d 'Manage financial accounts (list, add, edit)'
complete -c walnut -n "__fish_walnut_using_subcommand help; and not __fish_seen_subcommand_from add export import backup search summary config completions setup doctor vacuum account category analytics budget goal transfer theme settings recurring web help" -f -a "category" -d 'Manage expense and income categories (list, add, edit)'
complete -c walnut -n "__fish_walnut_using_subcommand help; and not __fish_seen_subcommand_from add export import backup search summary config completions setup doctor vacuum account category analytics budget goal transfer theme settings recurring web help" -f -a "analytics" -d 'Predictive cashflow forecasting, runway clock, subscription audit, and anomaly detection'
complete -c walnut -n "__fish_walnut_using_subcommand help; and not __fish_seen_subcommand_from add export import backup search summary config completions setup doctor vacuum account category analytics budget goal transfer theme settings recurring web help" -f -a "budget" -d 'Manage spending budgets and limits (list, add, edit, delete)'
complete -c walnut -n "__fish_walnut_using_subcommand help; and not __fish_seen_subcommand_from add export import backup search summary config completions setup doctor vacuum account category analytics budget goal transfer theme settings recurring web help" -f -a "goal" -d 'Manage savings and financial goals (list, add, edit, delete)'
complete -c walnut -n "__fish_walnut_using_subcommand help; and not __fish_seen_subcommand_from add export import backup search summary config completions setup doctor vacuum account category analytics budget goal transfer theme settings recurring web help" -f -a "transfer" -d 'Transfer funds between two accounts'
complete -c walnut -n "__fish_walnut_using_subcommand help; and not __fish_seen_subcommand_from add export import backup search summary config completions setup doctor vacuum account category analytics budget goal transfer theme settings recurring web help" -f -a "theme" -d 'Manage visual themes (list available themes, install theme files, or activate a theme)'
complete -c walnut -n "__fish_walnut_using_subcommand help; and not __fish_seen_subcommand_from add export import backup search summary config completions setup doctor vacuum account category analytics budget goal transfer theme settings recurring web help" -f -a "settings" -d 'Interactive settings manager (pop up an interactive UI to edit and view all settings)'
complete -c walnut -n "__fish_walnut_using_subcommand help; and not __fish_seen_subcommand_from add export import backup search summary config completions setup doctor vacuum account category analytics budget goal transfer theme settings recurring web help" -f -a "recurring" -d 'Manage recurring transaction schedules and subscriptions (list, add, edit, materialize)'
complete -c walnut -n "__fish_walnut_using_subcommand help; and not __fish_seen_subcommand_from add export import backup search summary config completions setup doctor vacuum account category analytics budget goal transfer theme settings recurring web help" -f -a "web" -d 'Run the browser application and its local API server'
complete -c walnut -n "__fish_walnut_using_subcommand help; and not __fish_seen_subcommand_from add export import backup search summary config completions setup doctor vacuum account category analytics budget goal transfer theme settings recurring web help" -f -a "help" -d 'Print this message or the help of the given subcommand(s)'
complete -c walnut -n "__fish_walnut_using_subcommand help; and __fish_seen_subcommand_from config" -f -a "get" -d 'Get the current value of a configuration key'
complete -c walnut -n "__fish_walnut_using_subcommand help; and __fish_seen_subcommand_from config" -f -a "set" -d 'Set a configuration key to a new value'
complete -c walnut -n "__fish_walnut_using_subcommand help; and __fish_seen_subcommand_from config" -f -a "list" -d 'List all configured preferences and customization values'
complete -c walnut -n "__fish_walnut_using_subcommand help; and __fish_seen_subcommand_from account" -f -a "list" -d 'List all financial accounts with their balances and details'
complete -c walnut -n "__fish_walnut_using_subcommand help; and __fish_seen_subcommand_from account" -f -a "add" -d 'Add a new account (interactive prompt if flags omitted)'
complete -c walnut -n "__fish_walnut_using_subcommand help; and __fish_seen_subcommand_from account" -f -a "edit" -d 'Edit an existing account by ID or name'
complete -c walnut -n "__fish_walnut_using_subcommand help; and __fish_seen_subcommand_from account" -f -a "delete" -d 'Delete an account by ID or name'
complete -c walnut -n "__fish_walnut_using_subcommand help; and __fish_seen_subcommand_from category" -f -a "list" -d 'List all categories with their flow, icon, and hierarchy'
complete -c walnut -n "__fish_walnut_using_subcommand help; and __fish_seen_subcommand_from category" -f -a "add" -d 'Add a new category (interactive prompt if flags omitted)'
complete -c walnut -n "__fish_walnut_using_subcommand help; and __fish_seen_subcommand_from category" -f -a "edit" -d 'Edit an existing category by ID or name'
complete -c walnut -n "__fish_walnut_using_subcommand help; and __fish_seen_subcommand_from category" -f -a "delete" -d 'Delete a category by ID or name'
complete -c walnut -n "__fish_walnut_using_subcommand help; and __fish_seen_subcommand_from category" -f -a "learn" -d 'Train auto-categorization associations from historical transactions'
complete -c walnut -n "__fish_walnut_using_subcommand help; and __fish_seen_subcommand_from analytics" -f -a "forecast" -d 'Project daily cash balances across 30, 60, or 90-day time horizons'
complete -c walnut -n "__fish_walnut_using_subcommand help; and __fish_seen_subcommand_from analytics" -f -a "runway" -d 'Calculate net operational burn rate and runway days until cash depletion'
complete -c walnut -n "__fish_walnut_using_subcommand help; and __fish_seen_subcommand_from analytics" -f -a "subscriptions" -d 'Audit repeating subscriptions, annualized burdens, and creeping price hikes'
complete -c walnut -n "__fish_walnut_using_subcommand help; and __fish_seen_subcommand_from analytics" -f -a "anomalies" -d 'Detect statistical spending outliers and category transaction spikes'
complete -c walnut -n "__fish_walnut_using_subcommand help; and __fish_seen_subcommand_from budget" -f -a "list" -d 'List all budgets with their current progress, spend, and limits'
complete -c walnut -n "__fish_walnut_using_subcommand help; and __fish_seen_subcommand_from budget" -f -a "add" -d 'Add a new spending budget'
complete -c walnut -n "__fish_walnut_using_subcommand help; and __fish_seen_subcommand_from budget" -f -a "edit" -d 'Edit an existing budget by ID or name'
complete -c walnut -n "__fish_walnut_using_subcommand help; and __fish_seen_subcommand_from budget" -f -a "delete" -d 'Delete a budget by ID or name'
complete -c walnut -n "__fish_walnut_using_subcommand help; and __fish_seen_subcommand_from goal" -f -a "list" -d 'List all savings, spending, or loan goals'
complete -c walnut -n "__fish_walnut_using_subcommand help; and __fish_seen_subcommand_from goal" -f -a "add" -d 'Add a new goal'
complete -c walnut -n "__fish_walnut_using_subcommand help; and __fish_seen_subcommand_from goal" -f -a "edit" -d 'Edit an existing goal by ID or name'
complete -c walnut -n "__fish_walnut_using_subcommand help; and __fish_seen_subcommand_from goal" -f -a "delete" -d 'Delete a goal by ID or name'
complete -c walnut -n "__fish_walnut_using_subcommand help; and __fish_seen_subcommand_from theme" -f -a "list" -d 'List all discovered themes and theme file paths'
complete -c walnut -n "__fish_walnut_using_subcommand help; and __fish_seen_subcommand_from theme" -f -a "install" -d 'Install all default theme TOML files to ~/.config/walnut/themes/'
complete -c walnut -n "__fish_walnut_using_subcommand help; and __fish_seen_subcommand_from theme" -f -a "set" -d 'Set the active theme in configuration'
complete -c walnut -n "__fish_walnut_using_subcommand help; and __fish_seen_subcommand_from recurring" -f -a "list" -d 'List all recurring schedules and active subscriptions'
complete -c walnut -n "__fish_walnut_using_subcommand help; and __fish_seen_subcommand_from recurring" -f -a "add" -d 'Add a new recurring transaction schedule'
complete -c walnut -n "__fish_walnut_using_subcommand help; and __fish_seen_subcommand_from recurring" -f -a "edit" -d 'Edit an existing recurring schedule (preserves previous occurrences)'
complete -c walnut -n "__fish_walnut_using_subcommand help; and __fish_seen_subcommand_from recurring" -f -a "materialize" -d 'Materialize due recurring transactions up to a given date'
complete -c walnut -n "__fish_walnut_using_subcommand help; and __fish_seen_subcommand_from recurring" -f -a "skip" -d 'Skip one scheduled date without shifting the recurrence anchor'
complete -c walnut -n "__fish_walnut_using_subcommand help; and __fish_seen_subcommand_from recurring" -f -a "postpone" -d 'Postpone one scheduled date while keeping the recurrence anchor unchanged'
