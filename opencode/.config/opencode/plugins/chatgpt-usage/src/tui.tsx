import { Plugin } from "@opencode/plugin/tui";
import { createSignal } from "solid-js";
import { ChatGPTUsage, type UsageState } from "./rpc";

const initialState: UsageState = {
    status: "loading",
    updatedAt: null,
    planType: null,
    limits: [],
    error: null,
};

export default Plugin.define({
    id: "chatgpt-usage-tui",
    async setup(context) {
        const usage = context.client.rpc(ChatGPTUsage);
        const [state, setState] = createSignal<UsageState>(initialState);
        const unsubscribe = usage.events.on("updated", (event) => {
            setState(event.data as unknown as UsageState);
        });

        try {
            setState((await usage.read({})) as unknown as UsageState);
        } catch (error) {
            setState({
                ...initialState,
                status: "error",
                updatedAt: Date.now(),
                error: error instanceof Error ? error.message : String(error),
            });
        }

        const render = () => (
            <text fg={context.theme.text.base}>{formatState(state())}</text>
        );
        const removeSidebar = context.ui.slot({
            append: "sidebar.footer",
            render,
        });

        context.keymap.layer(() => ({
            mode: "global",
            commands: [
                {
                    id: "chatgpt-usage.refresh",
                    title: "Refresh ChatGPT usage",
                    group: "ChatGPT",
                    palette: true,
                    slash: { name: "usage-refresh" },
                    run: async () => {
                        setState(
                            (await usage.refresh({})) as unknown as UsageState,
                        );
                    },
                },
            ],
        }));

        return () => {
            unsubscribe();
            removeSidebar();
        };
    },
});

function formatState(state: UsageState) {
    if (state.status === "loading") return "Loading ChatGPT usage…";

    const limit =
        state.limits.find((candidate) => candidate.id === "codex") ??
        state.limits[0];
    const windows = [limit?.primary, limit?.secondary].filter(
        (window) => window != null,
    );
    const parts: string[] = [];
    for (const [label, minutes, resetFormat] of [
        ["5h", 300, { hour: "2-digit", minute: "2-digit", hourCycle: "h23" }],
        ["7d", 10_080, { weekday: "short" }],
    ] as const) {
        const window = windows.find(
            (candidate) => candidate.windowDurationMins === minutes,
        );
        if (!window) continue;
        const left = Math.max(0, Math.min(100, 100 - window.usedPercent));
        const reset = formatReset(window.resetsAt, resetFormat);
        parts.push(`${label} ${Math.round(left)}%${reset ? ` ↻${reset}` : ""}`);
    }

    if (parts.length === 0) return "ChatGPT usage unavailable";
    return parts.join(" · ") + (state.status === "error" ? " !" : "");
}

function formatReset(
    timestamp: number | null,
    options: Intl.DateTimeFormatOptions,
) {
    if (timestamp === null) return null;

    const reset = new Date(timestamp * 1_000);
    if (Number.isNaN(reset.getTime())) return null;

    return new Intl.DateTimeFormat(undefined, options).format(reset);
}
