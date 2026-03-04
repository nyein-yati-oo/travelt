import { render } from "@testing-library/react";
import { act } from "react";
import { vi } from "vitest";
import { useAuth } from "./useAuth";
import { createSupabaseMock } from "@/test/supabase-mock";

const { supabaseMock } = vi.hoisted(() => ({
  supabaseMock: createSupabaseMock(),
}));

vi.mock("@/integrations/supabase/client", () => ({
  supabase: supabaseMock.supabase,
}));

const Probe = () => {
  const { user, loading } = useAuth();
  return <div>{loading ? "loading" : user?.id ?? "no-user"}</div>;
};

describe("useAuth", () => {
  beforeEach(() => {
    vi.clearAllMocks();
    supabaseMock.supabase.auth.getSession.mockResolvedValue({
      data: {
        session: {
          user: {
            id: "session-user",
          },
        },
      },
    });
  });

  it("hydrates the current session and reacts to auth changes", async () => {
    const view = render(<Probe />);

    expect(await view.findByText("session-user")).toBeInTheDocument();
    expect(supabaseMock.supabase.auth.onAuthStateChange).toHaveBeenCalled();

    const mockCalls = (supabaseMock.supabase.auth.onAuthStateChange as any).mock.calls;
    const authListener = mockCalls[0][0] as (event: string, session: { user: { id: string } }) => void;

    act(() => {
      authListener("SIGNED_IN", {
        user: {
          id: "next-user",
        },
      });
    });

    expect(view.getByText("next-user")).toBeInTheDocument();
  });
});
