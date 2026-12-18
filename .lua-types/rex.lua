---@meta
-- Rex provides this global at runtime.
-- https://www.superlogical.com/rex/docs/reference/lua

---@class RexContext
---@field session_id? string
---@field block_id? string
---@field client_id? string
---@field origin? string
---@field server? string

---@class RexKeyEvent
---@field keybinding string
---@field prefix? string[]

---@alias RexKeyHandler fun(ctx: RexContext, event: RexKeyEvent): boolean?
---@alias RexEventHandler fun(ctx: RexContext, event: table)
---@alias RexEventFilter table|fun(event: table, ctx: RexContext): boolean
---@alias RexRpcMethod fun(args: table): table?, string?
---@alias RexBlockMethod fun(self: RexBlockHandle, args: table): table?, string?

---@class RexBindingFilter
---@field key? string
---@field mode? string
---@field action? string

---@class RexBinding
---@field key string
---@field mode? string
---@field action? string
---@field fn? RexKeyHandler
---@field args? table
---@field source string

---@class RexModeOptions
---@field exclusive? boolean

---@class RexMode
---@field name string
---@field exclusive boolean
---@field source string

---@class RexAction
---@field name string
---@field title string
---@field run fun(ctx: RexContext, args: table): any
---@field description? string
---@field category? string
---@field keywords? string
---@field args? table
---@field repeats? boolean

---@alias RexPromptError "cancelled"|"timeout"|"no_client"|"unsupported"|"busy"|"failed"

---@class RexInputOptions
---@field title string
---@field placeholder? string
---@field value? string
---@field confirm? string
---@field timeout? number

---@class RexPickItem
---@field id string
---@field title? string
---@field subtitle? string
---@field icon? string
---@field detail? string
---@field selected? boolean

---@class RexPickOptions : RexInputOptions
---@field items (string|RexPickItem)[]
---@field multiple? boolean
---@field allow_other? boolean

---@class RexPickSingle : RexPickOptions
---@field multiple? false
---@field allow_other? false

---@class RexPickSingleOrText : RexPickOptions
---@field multiple? false
---@field allow_other true

---@class RexPickMultiple : RexPickOptions
---@field multiple true
---@field allow_other? false

---@class RexPickText
---@field text string

---@class RexPicker
---@overload fun(opts: RexPickSingle): string?, RexPromptError?, string?
---@overload fun(opts: RexPickSingleOrText): (string|RexPickText)?, RexPromptError?, string?
---@overload fun(opts: RexPickMultiple): string[]?, RexPromptError?, string?
---@overload fun(opts: RexPickOptions): (string|string[]|RexPickText)?, RexPromptError?, string?

---@class RexUi
---@field input fun(opts: RexInputOptions): string?, RexPromptError?, string?
---@field pick RexPicker

---@class RexTerminalOptions
---@field command? string[]
---@field shell? string
---@field cwd? string
---@field initial_input? string
---@field exit? { on_completion: boolean }
---@field [string] any # A block creator can accept additional options.

---@class RexLayoutBlock
---@field flavor string
---@field options? RexTerminalOptions
---@field label? string

---@alias RexLayout { block: RexLayoutBlock }|{ split: RexLayoutSplit }
---@alias RexSplitDirection "horizontal"|"vertical"

---@class RexLayoutSplit
---@field direction RexSplitDirection
---@field before RexLayout
---@field after RexLayout
---@field ratio? number

---@class RexLayoutBuilder
---@field block fun(spec: RexLayoutBlock): RexLayout
---@field horizontal fun(ratio: number, before: RexLayout, after: RexLayout): RexLayout
---@field vertical fun(ratio: number, before: RexLayout, after: RexLayout): RexLayout

---@class RexInitialWindow
---@field window_label? string
---@field layout RexLayout
---@field focus? boolean

---@class RexNewWindowOptions : RexInitialWindow
---@field session_id? string # Uses the current session when omitted on the local server.
---@field idempotency_key? string

---@class RexNewWindowResult
---@field window_id string
---@field block_ids string[]
---@field [string] any

---@class RexCreateSessionOptions
---@field label? string
---@field initial_windows? RexInitialWindow[]
---@field idempotency_key? string

---@class RexCreateSessionResult
---@field session_id string
---@field [string] any

---@class RexServerCall
---@overload fun(method: "session.create", args?: RexCreateSessionOptions): RexCreateSessionResult?, string?
---@overload fun(method: string, args?: table): table?, string?

---@class RexSessionApi
---@field view RexRpcMethod
---@field list_blocks RexRpcMethod
---@field list_clients RexRpcMethod
---@field describe_block RexRpcMethod
---@field new_window fun(args: RexNewWindowOptions): RexNewWindowResult?, string?
---@field new_split RexRpcMethod
---@field new_block RexRpcMethod
---@field new_layer RexRpcMethod
---@field close_window RexRpcMethod
---@field close_layer RexRpcMethod
---@field move_block RexRpcMethod
---@field swap_blocks RexRpcMethod
---@field detach_block RexRpcMethod
---@field float_block RexRpcMethod
---@field zoom_block RexRpcMethod
---@field resize_pane RexRpcMethod
---@field resize_layer RexRpcMethod
---@field set_layer_state RexRpcMethod
---@field raise_layer RexRpcMethod
---@field lower_layer RexRpcMethod
---@field move_window RexRpcMethod
---@field focus_block RexRpcMethod
---@field focus_window RexRpcMethod
---@field focus_direction RexRpcMethod
---@field focus_next_pane RexRpcMethod
---@field focus_previous_pane RexRpcMethod
---@field focus_next_window RexRpcMethod
---@field focus_previous_window RexRpcMethod
---@field set_label RexRpcMethod
---@field set_window_label RexRpcMethod
---@field set_block_label RexRpcMethod
---@field own_block RexRpcMethod
---@field disown_block RexRpcMethod
---@field attach RexRpcMethod # Scripts only.
---@field detach RexRpcMethod # Scripts only.
---@field help RexRpcMethod
---@field [string] RexRpcMethod # The server can provide additional methods.

---@class RexClientApi
---@field queue fun(name: string, args?: table) # In an action, runs after the action returns.
---@field perform RexRpcMethod
---@field inspect RexRpcMethod
---@field set_label RexRpcMethod
---@field undo_close RexRpcMethod
---@field [string] RexRpcMethod

---@class RexTerminalProcess
---@field cwd? string
---@field [string] any

---@class RexTerminalProcessResult
---@field foreground? RexTerminalProcess
---@field child? RexTerminalProcess

---@alias RexTerminalMethod
---| "format" | "process" | "pwd" | "title" | "size" | "write" | "input"
---| "reset" | "clear" | "resize" | "set_theme" | "program_status"
---| "program_resume_records" | "list_dir" | "ports" | "modes" | "input_mode"
---| "clipboard_read" | "blob_read" | "upload_begin" | "download_begin"

---@class RexBlockCall
---@overload fun(creator: "com.superlogical.terminal", method: "process", args?: table): RexTerminalProcessResult?, string?
---@overload fun(creator: "com.superlogical.terminal", method: RexTerminalMethod, args?: table): table?, string?
---@overload fun(creator: string, method: string, args?: table): table?, string?

---@class RexBlockHandle
---@field id string
---@field session_id string
---@field close fun(self: RexBlockHandle, args?: table): table?, string?
---@field event fun(self: RexBlockHandle, event: table): true?, string?
---@field call fun(self: RexBlockHandle, name: string, args?: table): table?, string?
---@field [RexTerminalMethod] RexBlockMethod
---@field [string] RexBlockMethod

---@class RexBlockApi
---@overload fun(target?: string, creator?: string): RexBlockHandle?, string?
---@field call RexBlockCall

---@class RexServer
---@field session RexSessionApi
---@field block RexBlockApi
---@field call RexServerCall

---@class RexHost
---@field label string
---@field endpoints? string[] # Supply this or endpoint.
---@field endpoint? string
---@field id? string
---@field icon? string

---@class RexMatcher

---@class RexPrefixMatcher : RexMatcher
---@overload fun(opts?: { prefix?: string }): RexMatcher

---@class RexMatch
---@field uuid RexPrefixMatcher
---@field id RexPrefixMatcher
---@field name RexPrefixMatcher
---@field any RexMatcher
---@field under fun(directory: string): RexMatcher

---@class RexExecCommonOptions
---@field cwd? string
---@field env? table<string, string|false>
---@field clear_env? boolean
---@field timeout? number
---@field text? boolean

---@class RexExecOptions : RexExecCommonOptions
---@field stdin? string
---@field stdout? boolean
---@field stderr? boolean

---@alias RexOutputHandler fun(chunk: string)

---@class RexExecStartOptions : RexExecCommonOptions
---@field stdin? string|true
---@field stdout? boolean|RexOutputHandler
---@field stderr? boolean|RexOutputHandler
---@field detach? boolean

---@class RexExecResult
---@field code integer
---@field signal? string
---@field stdout string
---@field stderr string
---@field timed_out boolean
---@field ok boolean

---@class RexExecHandle
---@field pid integer
---@field wait fun(self: RexExecHandle, seconds?: number): RexExecResult?, "timeout"?
---@field write fun(self: RexExecHandle, data: string): true?, string?
---@field close_stdin fun(self: RexExecHandle)
---@field kill fun(self: RexExecHandle, signal?: string|integer)
---@field running fun(self: RexExecHandle): boolean

---@class RexExecSessionOptions
---@field cwd? string
---@field block? string|RexBlockHandle
---@field env? table<string, string|false>
---@field interactive? boolean
---@field timeout? number
---@field max_bytes? integer

---@class RexExecSessionResult
---@field code integer
---@field output string
---@field timed_out boolean
---@field truncated boolean
---@field ok boolean

---@class RexExec
---@overload fun(argv: string[], opts?: RexExecOptions): RexExecResult?, string?
---@field start fun(argv: string[], opts?: RexExecStartOptions): RexExecHandle?, string?
---@field session fun(argv: string[], opts?: RexExecSessionOptions): RexExecSessionResult?, string?

---@class RexTimer
---@field cancel fun(self: RexTimer)
---@field active fun(self: RexTimer): boolean

---@class RexJson
---@field encode fun(value: any, opts?: { indent?: boolean }): string?, string?
---@field decode fun(text: string): any, string?

---@alias RexLogLevel "debug"|"info"|"warn"|"error"

---@class Rex
---@field ui RexUi
---@field session RexSessionApi
---@field client RexClientApi
---@field call RexServerCall
---@field block RexBlockApi
---@field layout RexLayoutBuilder
---@field match RexMatch
---@field exec RexExec
---@field json RexJson
---@field args? table # Scripts only.
---@field session_id? string # Scripts only.
---@field block_id? string # Scripts only.
---@field client_id? string # Scripts only.
rex = {}

---Bind a key or sequence. Return true from a handler to consume the key.
---@overload fun(key: string, handler: RexKeyHandler)
---@param key string
---@param action string
---@param args? table
function rex.bind(key, action, args) end

---@overload fun(mode: { mode: string })
---@overload fun(binding: RexBinding): integer
---@param key string
---@param target? string|RexKeyHandler
---@return integer
function rex.unbind(key, target) end

---@param name string
---@param opts? RexModeOptions
function rex.mode(name, opts) end

---@param filter? RexBindingFilter
---@return RexBinding[]
function rex.bindings(filter) end

---@return RexMode[]
function rex.modes() end

---@param spec RexAction
function rex.action(spec) end

---@param name string
---@param args? table
---@return any result
---@return string? error
function rex.invoke(name, args) end

---Subscribe to an event at script load.
---@param event string
---@param handler RexEventHandler
function rex.on(event, handler) end

---Wait for a matching event in a script.
---@overload fun(event: string, timeout: number): table?, RexContext|"timeout"
---@param event string
---@param filter? RexEventFilter
---@param timeout? number
---@return table? event
---@return RexContext|"timeout" context_or_error
function rex.wait(event, filter, timeout) end

---Pause a script.
---@param seconds number
function rex.sleep(seconds) end

---End a script.
---@param code? integer
function rex.stop(code) end

---@param spec RexHost
function rex.host(spec) end

---@return string[]
function rex.servers() end

---@param label string
---@return RexServer
function rex.server(label) end

---@param key string
---@param value boolean|number|string|table
function rex.set(key, value) end

---Run a function once after a delay. Scripts only.
---@param seconds number
---@param handler fun(ctx: RexContext)
---@return RexTimer
function rex.after(seconds, handler) end

---Run a function at a regular interval. Scripts only.
---@param seconds number
---@param handler fun(ctx: RexContext)
---@return RexTimer
function rex.every(seconds, handler) end

---@overload fun(level: RexLogLevel, message: string)
---@param message string
function rex.log(message) end
