import { vi } from "vitest";

type QueryFilter = {
  type: "eq";
  column: string;
  value: unknown;
};

export type QueryState = {
  table: string;
  operation: "select" | "insert" | "update" | "delete" | "upsert";
  columns?: string;
  payload?: unknown;
  filters: QueryFilter[];
  orderBy?: { column: string; options?: unknown };
  limit?: number;
  mode?: "then" | "maybeSingle" | "single";
};

type QueryResult = {
  data?: unknown;
  error?: { message: string } | null;
};

export const createSupabaseMock = () => {
  const calls: QueryState[] = [];
  let resolver: (query: QueryState) => QueryResult | Promise<QueryResult> = () => ({
    data: null,
    error: null,
  });

  const execute = async (query: QueryState) => {
    const result = await resolver(query);
    return result ?? { data: null, error: null };
  };

  const buildQuery = (table: string) => {
    const state: QueryState = {
      table,
      operation: "select",
      filters: [],
    };

    calls.push(state);

    const chain: any = {
      select: vi.fn((columns = "*") => {
        state.operation = "select";
        state.columns = columns;
        return chain;
      }),
      insert: vi.fn((payload: unknown) => {
        state.operation = "insert";
        state.payload = payload;
        return chain;
      }),
      update: vi.fn((payload: unknown) => {
        state.operation = "update";
        state.payload = payload;
        return chain;
      }),
      delete: vi.fn(() => {
        state.operation = "delete";
        return chain;
      }),
      upsert: vi.fn((payload: unknown) => {
        state.operation = "upsert";
        state.payload = payload;
        return chain;
      }),
      eq: vi.fn((column: string, value: unknown) => {
        state.filters.push({ type: "eq", column, value });
        return chain;
      }),
      order: vi.fn((column: string, options?: unknown) => {
        state.orderBy = { column, options };
        return chain;
      }),
      limit: vi.fn((value: number) => {
        state.limit = value;
        return chain;
      }),
      maybeSingle: vi.fn(() => execute({ ...state, filters: [...state.filters], mode: "maybeSingle" })),
      single: vi.fn(() => execute({ ...state, filters: [...state.filters], mode: "single" })),
      then: (onFulfilled: (value: QueryResult) => unknown, onRejected?: (reason: unknown) => unknown) =>
        Promise.resolve(execute({ ...state, filters: [...state.filters], mode: "then" })).then(onFulfilled, onRejected),
      catch: (onRejected: (reason: unknown) => unknown) =>
        Promise.resolve(execute({ ...state, filters: [...state.filters], mode: "then" })).catch(onRejected),
      finally: (onFinally: () => void) =>
        Promise.resolve(execute({ ...state, filters: [...state.filters], mode: "then" })).finally(onFinally),
    };

    return chain;
  };

  const storageFrom = vi.fn((bucket: string) => ({
    getPublicUrl: vi.fn((path: string) => ({
      data: { publicUrl: `https://cdn.test/${bucket}/${path}` },
    })),
  }));

  return {
    supabase: {
      from: vi.fn((table: string) => buildQuery(table)),
      storage: {
        from: storageFrom,
      },
      auth: {
        getSession: vi.fn(async () => ({ data: { session: null } })),
        onAuthStateChange: vi.fn(() => ({
          data: {
            subscription: {
              unsubscribe: vi.fn(),
            },
          },
        })),
      },
    },
    setQueryResolver(nextResolver: typeof resolver) {
      resolver = nextResolver;
    },
    getCalls() {
      return calls.map((call) => ({ ...call, filters: [...call.filters] }));
    },
    resetCalls() {
      calls.length = 0;
    },
  };
};
