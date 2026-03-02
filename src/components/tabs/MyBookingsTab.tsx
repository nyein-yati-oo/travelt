import { useState, useEffect } from "react";
import { supabase } from "@/integrations/supabase/client";
import { Card, CardContent, CardHeader, CardTitle } from "@/components/ui/card";
import { Table, TableBody, TableCell, TableHead, TableHeader, TableRow } from "@/components/ui/table";
import { Badge } from "@/components/ui/badge";
import { Button } from "@/components/ui/button";
import { Dialog, DialogContent, DialogHeader, DialogTitle } from "@/components/ui/dialog";
import { Textarea } from "@/components/ui/textarea";
import { Label } from "@/components/ui/label";
import { useToast } from "@/hooks/use-toast";
import { RefreshCw, Plane, Bus, Hotel, Package, Settings } from "lucide-react";

interface MyBookingsTabProps {
  userId: string;
}

const typeIcon = (type: string) => {
  switch (type) {
    case "FLIGHT": return <Plane className="h-4 w-4" />;
    case "BUS": return <Bus className="h-4 w-4" />;
    case "HOTEL": return <Hotel className="h-4 w-4" />;
    case "CUSTOMIZE": return <Settings className="h-4 w-4" />;
    default: return <Package className="h-4 w-4" />;
  }
};

const statusVariant = (s: string): "default" | "destructive" | "secondary" | "outline" => {
  if (s === "CONFIRMED" || s === "PAID") return "default";
  if (s === "CANCELED") return "destructive";
  if (s === "CANCEL_REQUESTED") return "outline";
  return "secondary";
};

const MyBookingsTab = ({ userId }: MyBookingsTabProps) => {
  const [bookings, setBookings] = useState<any[]>([]);
  const [loading, setLoading] = useState(true);
  const [cancelDialog, setCancelDialog] = useState<any>(null);
  const [cancelReason, setCancelReason] = useState("");
  const { toast } = useToast();

  const fetchBookings = async () => {
    setLoading(true);
    const { data } = await supabase
      .from("bookings")
      .select("*, cities:destination_city_id(name)")
      .eq("user_id", userId)
      .order("created_at", { ascending: false });
    setBookings(data || []);
    setLoading(false);
  };

  useEffect(() => { fetchBookings(); }, [userId]);

  const canCancel = (b: any) => b.status === "CONFIRMED" || b.status === "PAID";
  const isPendingCancel = (b: any) => b.status === "CANCEL_REQUESTED";

  const handleCancelRequest = async () => {
    if (!cancelDialog || !cancelReason.trim()) {
      toast({ title: "Required", description: "Please provide a reason.", variant: "destructive" });
      return;
    }

    // Check for existing pending cancellation request
    const { data: existing } = await supabase
      .from("cancellation_requests")
      .select("id")
      .eq("booking_id", cancelDialog.id)
      .eq("status", "PENDING")
      .maybeSingle();

    if (existing) {
      toast({ title: "Already Requested", description: "A cancellation request is already pending for this booking.", variant: "destructive" });
      setCancelDialog(null);
      setCancelReason("");
      return;
    }

    const createdAt = new Date(cancelDialog.created_at);
    const now = new Date();
    const hoursDiff = (now.getTime() - createdAt.getTime()) / (1000 * 60 * 60);
    const finalTotal = Number(cancelDialog.final_total);

    let cancellationFee = 0;
    let refundAmount = finalTotal;

    if (hoursDiff > 24) {
      cancellationFee = finalTotal * 0.10;
      refundAmount = finalTotal - cancellationFee;
    }

    const { error: reqError } = await supabase.from("cancellation_requests").insert({
      booking_id: cancelDialog.id,
      user_id: userId,
      request_reason: cancelReason,
      refund_amount: refundAmount,
      cancellation_fee: cancellationFee,
      status: "PENDING",
    });

    if (reqError) {
      toast({ title: "Error", description: reqError.message, variant: "destructive" });
      return;
    }

    await supabase.from("bookings").update({ status: "CANCEL_REQUESTED" }).eq("id", cancelDialog.id);

    toast({ title: "Request Submitted", description: `Cancellation request sent. Refund: $${refundAmount.toFixed(2)}` });
    setCancelDialog(null);
    setCancelReason("");
    fetchBookings();
  };

  if (loading) {
    return (
      <div className="flex items-center justify-center py-12">
        <div className="flex flex-col items-center gap-3">
          <div className="animate-spin h-8 w-8 border-4 border-primary border-t-transparent rounded-full" />
          <p className="text-muted-foreground text-sm">Loading bookings...</p>
        </div>
      </div>
    );
  }

  return (
    <div className="space-y-6 animate-fade-in">
      <Card className="shadow-card border-0">
        <CardHeader className="flex flex-row items-center justify-between">
          <CardTitle className="text-primary">My Bookings</CardTitle>
          <Button variant="outline" size="sm" onClick={fetchBookings} className="gap-1.5">
            <RefreshCw className="h-4 w-4" /> Refresh
          </Button>
        </CardHeader>
        <CardContent>
          {bookings.length === 0 ? (
            <p className="text-muted-foreground text-sm text-center py-8">No bookings yet. Start exploring packages and services!</p>
          ) : (
            <div className="overflow-x-auto">
              <Table>
                <TableHeader>
                  <TableRow>
                    <TableHead>Code</TableHead>
                    <TableHead>Type</TableHead>
                    <TableHead>Destination</TableHead>
                    <TableHead>Dates</TableHead>
                    <TableHead>Passengers</TableHead>
                    <TableHead>Total</TableHead>
                    <TableHead>Points</TableHead>
                    <TableHead>Status</TableHead>
                    <TableHead>Action</TableHead>
                  </TableRow>
                </TableHeader>
                <TableBody>
                  {bookings.map((b) => (
                    <TableRow key={b.id}>
                      <TableCell className="font-mono text-sm">{b.booking_code}</TableCell>
                      <TableCell>
                        <div className="flex items-center gap-1.5">
                          {typeIcon(b.booking_type)}
                          <span className="text-xs">{b.booking_type}</span>
                        </div>
                      </TableCell>
                      <TableCell>{(b.cities as any)?.name || "—"}</TableCell>
                      <TableCell className="text-sm whitespace-nowrap">{b.start_date} → {b.end_date}</TableCell>
                      <TableCell className="text-sm">{b.adults}A {b.children ? `+ ${b.children}C` : ""}</TableCell>
                      <TableCell className="font-semibold">${Number(b.final_total).toFixed(2)}</TableCell>
                      <TableCell className="text-sm text-primary">+{b.points_earned || 0}</TableCell>
                      <TableCell><Badge variant={statusVariant(b.status)}>{b.status}</Badge></TableCell>
                      <TableCell>
                        {canCancel(b) && (
                          <Button size="sm" variant="destructive" onClick={() => setCancelDialog(b)}>
                            Cancel
                          </Button>
                        )}
                        {isPendingCancel(b) && (
                          <span className="text-xs text-muted-foreground italic">Pending...</span>
                        )}
                      </TableCell>
                    </TableRow>
                  ))}
                </TableBody>
              </Table>
            </div>
          )}
        </CardContent>
      </Card>

      {/* Cancel dialog */}
      <Dialog open={!!cancelDialog} onOpenChange={(open) => !open && setCancelDialog(null)}>
        <DialogContent>
          <DialogHeader>
            <DialogTitle className="text-primary">Request Cancellation</DialogTitle>
          </DialogHeader>
          {cancelDialog && (
            <div className="space-y-4">
              <p className="text-sm text-muted-foreground">
                Booking: <span className="font-semibold">{cancelDialog.booking_code}</span> — Total: ${Number(cancelDialog.final_total).toFixed(2)}
              </p>
              {(() => {
                const hoursDiff = (new Date().getTime() - new Date(cancelDialog.created_at).getTime()) / (1000 * 60 * 60);
                const fee = hoursDiff > 24 ? Number(cancelDialog.final_total) * 0.10 : 0;
                return (
                  <div className="bg-accent p-3 rounded text-sm">
                    {hoursDiff <= 24 ? (
                      <p className="text-primary font-medium">✅ Free cancellation (within 24 hours)</p>
                    ) : (
                      <p className="text-destructive font-medium">⚠️ Cancellation fee: ${fee.toFixed(2)} (10%)</p>
                    )}
                    <p>Refund: ${(Number(cancelDialog.final_total) - fee).toFixed(2)}</p>
                  </div>
                );
              })()}
              <div className="space-y-2">
                <Label>Reason (required) *</Label>
                <Textarea value={cancelReason} onChange={e => setCancelReason(e.target.value)} placeholder="Why do you want to cancel?" />
              </div>
              <Button onClick={handleCancelRequest} disabled={!cancelReason.trim()} variant="destructive" className="w-full">
                Submit Cancellation Request
              </Button>
            </div>
          )}
        </DialogContent>
      </Dialog>
    </div>
  );
};

export default MyBookingsTab;
