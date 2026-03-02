import { useEffect, useMemo, useState } from "react";
import { supabase } from "@/integrations/supabase/client";
import { Dialog, DialogContent, DialogDescription, DialogHeader, DialogTitle } from "@/components/ui/dialog";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { Label } from "@/components/ui/label";
import { Select, SelectContent, SelectItem, SelectTrigger, SelectValue } from "@/components/ui/select";
import { RadioGroup, RadioGroupItem } from "@/components/ui/radio-group";
import { useToast } from "@/hooks/use-toast";
import { calculateBooking, generateBookingCode, getTierFromPoints } from "@/lib/booking-utils";

interface BookingDialogProps {
  pkg: any;
  userId: string;
  type: "PACKAGE" | "CUSTOMIZE" | "FLIGHT" | "BUS" | "HOTEL";
  onClose: () => void;
  prefillAdults?: number;
  prefillChildren?: number;
  prefillStartDate?: string;
  prefillEndDate?: string;
}

const FALLBACK_MEMBERSHIP = {
  points: 0,
  tier: "BRONZE",
};

const BookingDialog = ({ pkg, userId, type, onClose, prefillAdults, prefillChildren, prefillStartDate, prefillEndDate }: BookingDialogProps) => {
  const [startDate, setStartDate] = useState(prefillStartDate || "");
  const [endDate, setEndDate] = useState(prefillEndDate || "");
  const [adults, setAdults] = useState(prefillAdults || pkg.recommended_adults || 2);
  const [children, setChildren] = useState(prefillChildren || pkg.recommended_children || 0);
  const [transport, setTransport] = useState<"FLIGHT" | "BUS">(pkg._preselectedTransportType || "FLIGHT");
  const [transportOptions, setTransportOptions] = useState<any[]>([]);
  const [selectedTransportId, setSelectedTransportId] = useState(pkg._preselectedTransportId || "");
  const [departureCity, setDepartureCity] = useState<string>(pkg._preselectedDepartureCity || "all");
  const [offerCode, setOfferCode] = useState("none");
  const [membership, setMembership] = useState<any>(FALLBACK_MEMBERSHIP);
  const [calculation, setCalculation] = useState<any>(null);
  const [submitting, setSubmitting] = useState(false);
  const { toast } = useToast();

  const requiresTransport = pkg.includes_transportation !== false;

  useEffect(() => {
    const fetchMembership = async () => {
      const { data } = await supabase.from("membership").select("*").eq("user_id", userId).maybeSingle();
      if (!data) {
        setMembership(FALLBACK_MEMBERSHIP);
        return;
      }
      setMembership({
        ...data,
        points: Number(data.points ?? 0),
        tier: data.tier || "BRONZE",
      });
    };

    fetchMembership();
  }, [userId]);

  useEffect(() => {
    if (!requiresTransport || !pkg.destination_city_id) {
      setTransportOptions([]);
      setSelectedTransportId("");
      setDepartureCity("all");
      return;
    }

    const fetchTransport = async () => {
      const cityId = pkg.destination_city_id;
      const city = await supabase
        .from("cities")
        .select("*, countries:country_id(id)")
        .eq("id", cityId)
        .maybeSingle();

      if (!city.data) return;

      const countryId = (city.data.countries as any)?.id || city.data.country_id;

      if (transport === "FLIGHT") {
        const { data } = await supabase
          .from("flights")
          .select("*")
          .or(`city_id.eq.${cityId},and(country_id.eq.${countryId},type.eq.COUNTRY_FLIGHT)`)
          .gte("seats_available", adults + children)
          .order("depart_time");
        setTransportOptions(data || []);
      } else {
        const { data } = await supabase
          .from("buses")
          .select("*")
          .eq("city_id", cityId)
          .gte("seats_available", adults + children)
          .order("depart_time");
        setTransportOptions(data || []);
      }
    };

    fetchTransport();
  }, [transport, pkg.destination_city_id, adults, children, requiresTransport]);

  const departureCities = useMemo(() => {
    return Array.from(new Set(transportOptions.map((option) => option.from_city).filter(Boolean))).sort();
  }, [transportOptions]);

  const visibleTransportOptions = useMemo(() => {
    if (departureCity === "all") return transportOptions;
    return transportOptions.filter((option) => option.from_city === departureCity);
  }, [transportOptions, departureCity]);

  useEffect(() => {
    if (!selectedTransportId || visibleTransportOptions.length === 0) return;
    const stillVisible = visibleTransportOptions.some((option) => option.id === selectedTransportId);
    if (!stillVisible) setSelectedTransportId("");
  }, [visibleTransportOptions, selectedTransportId]);

  useEffect(() => {
    if (!startDate || !endDate) {
      setCalculation(null);
      return;
    }

    const start = new Date(startDate);
    const end = new Date(endDate);
    if (end <= start) {
      setCalculation(null);
      return;
    }

    const nights = Math.ceil((end.getTime() - start.getTime()) / (1000 * 60 * 60 * 24));
    const selected = transportOptions.find((option) => option.id === selectedTransportId);

    const calc = calculateBooking({
      nights,
      adults,
      children,
      hotelPricePerNight: pkg.includes_hotel ? Number(pkg.hotel_price_per_night || 0) : 0,
      includesMeals: !!pkg.includes_meals,
      mealsPriceAdultPerDay: Number(pkg.meals_price_adult_per_day || 0),
      mealsPriceChildPerDay: Number(pkg.meals_price_child_per_day || 0),
      transportPriceAdult: requiresTransport && selected ? Number(selected.price_per_adult) : 0,
      transportPriceChild: requiresTransport && selected ? Number(selected.price_per_child) : 0,
      includesRoundTrip: !!pkg.includes_round_trip,
      transportationBase: Number(pkg.transportation_base || 0),
      basePackageFee: Number(pkg.base_package_fee || 0),
      tier: membership.tier || "BRONZE",
      userPoints: Number(membership.points ?? 0),
      offerCode: offerCode !== "none" ? offerCode : undefined,
    });

    setCalculation({ ...calc, nights });
  }, [
    startDate,
    endDate,
    adults,
    children,
    selectedTransportId,
    offerCode,
    membership,
    transportOptions,
    pkg,
    requiresTransport,
  ]);

  const handleBook = async () => {
    if (!calculation) return;

    const start = new Date(startDate);
    const end = new Date(endDate);
    if (end <= start) {
      toast({ title: "Invalid Dates", description: "End date must be after start date.", variant: "destructive" });
      return;
    }

    const selected = transportOptions.find((option) => option.id === selectedTransportId);

    if (requiresTransport) {
      if (!selectedTransportId || !selected) {
        toast({ title: "Select Transport", description: "Please select a flight or bus.", variant: "destructive" });
        return;
      }

      if (selected.seats_available < calculation.passengerTotal) {
        toast({ title: "Not enough seats", description: "Not enough seats available.", variant: "destructive" });
        return;
      }
    }

    setSubmitting(true);

    try {
      const bookingCode = generateBookingCode();
      const { error: bookingError } = await supabase.from("bookings").insert({
        booking_code: bookingCode,
        user_id: userId,
        destination_city_id: pkg.destination_city_id,
        booking_type: type,
        start_date: startDate,
        end_date: endDate,
        nights: calculation.nights,
        adults,
        children,
        passenger_total: calculation.passengerTotal,
        selected_transport: requiresTransport ? transport : null,
        selected_flight_id: requiresTransport && transport === "FLIGHT" ? selectedTransportId : null,
        selected_bus_id: requiresTransport && transport === "BUS" ? selectedTransportId : null,
        selected_package_id: pkg.id || null,
        tier_at_booking: membership.tier || "BRONZE",
        points_earned: calculation.pointsEarned,
        offer_code: offerCode !== "none" ? offerCode : null,
        offer_points_spent: calculation.offerPointsSpent,
        subtotal: calculation.subtotal,
        discount_amount: calculation.discountAmount,
        offer_discount_amount: calculation.offerDiscountAmount,
        final_total: calculation.finalTotal,
        status: "CONFIRMED",
      });

      if (bookingError) throw bookingError;

      if (requiresTransport && selected) {
        if (transport === "FLIGHT") {
          await supabase
            .from("flights")
            .update({ seats_available: selected.seats_available - calculation.passengerTotal })
            .eq("id", selectedTransportId);
        } else {
          await supabase
            .from("buses")
            .update({ seats_available: selected.seats_available - calculation.passengerTotal })
            .eq("id", selectedTransportId);
        }
      }

      if (pkg._selectedHotelId && typeof pkg._selectedHotelRooms === "number") {
        await supabase
          .from("hotels")
          .update({ available_rooms: Math.max(0, Number(pkg._selectedHotelRooms) - 1) })
          .eq("id", pkg._selectedHotelId);
      }

      const currentPoints = Number(membership.points ?? 0);
      const updatedPoints = Math.max(0, currentPoints - calculation.offerPointsSpent + calculation.pointsEarned);

      await supabase.from("membership").upsert(
        {
          user_id: userId,
          points: updatedPoints,
          tier: getTierFromPoints(updatedPoints),
        },
        { onConflict: "user_id" }
      );

      toast({ title: "Booking Confirmed!", description: `Code: ${bookingCode}. Points earned: ${calculation.pointsEarned}` });
      onClose();
    } catch (error: any) {
      toast({
        title: "Booking Failed",
        description: error?.message || "Something went wrong while confirming your booking.",
        variant: "destructive",
      });
    } finally {
      setSubmitting(false);
    }
  };

  return (
    <Dialog open onOpenChange={() => onClose()}>
      <DialogContent className="max-w-lg max-h-[90vh] overflow-y-auto">
        <DialogHeader>
          <DialogTitle className="text-primary">Book: {pkg.title}</DialogTitle>
          <DialogDescription>Choose your dates and confirm your booking details.</DialogDescription>
        </DialogHeader>

        <div className="space-y-4">
          <div className="grid grid-cols-2 gap-4">
            <div className="space-y-2">
              <Label>Start Date</Label>
              <Input type="date" value={startDate} onChange={(e) => setStartDate(e.target.value)} />
            </div>
            <div className="space-y-2">
              <Label>End Date</Label>
              <Input type="date" value={endDate} onChange={(e) => setEndDate(e.target.value)} />
            </div>
            <div className="space-y-2">
              <Label>Adults</Label>
              <Input type="number" min={1} value={adults} onChange={(e) => setAdults(Number(e.target.value))} />
            </div>
            <div className="space-y-2">
              <Label>Children</Label>
              <Input type="number" min={0} value={children} onChange={(e) => setChildren(Number(e.target.value))} />
            </div>
          </div>

          {requiresTransport && (
            <>
              <div className="space-y-2">
                <Label>Transport Type</Label>
                <RadioGroup
                  value={transport}
                  onValueChange={(value) => {
                    setTransport(value as "FLIGHT" | "BUS");
                    setDepartureCity("all");
                    setSelectedTransportId("");
                  }}
                  className="flex gap-4"
                >
                  <div className="flex items-center gap-2">
                    <RadioGroupItem value="FLIGHT" id="flight" />
                    <Label htmlFor="flight">Flight</Label>
                  </div>
                  <div className="flex items-center gap-2">
                    <RadioGroupItem value="BUS" id="bus" />
                    <Label htmlFor="bus">Bus</Label>
                  </div>
                </RadioGroup>
              </div>

              <div className="space-y-2">
                <Label>Departure City</Label>
                <Select
                  value={departureCity}
                  onValueChange={(value) => {
                    setDepartureCity(value);
                    setSelectedTransportId("");
                  }}
                >
                  <SelectTrigger>
                    <SelectValue placeholder="Choose departure city" />
                  </SelectTrigger>
                  <SelectContent>
                    <SelectItem value="all">All departure cities</SelectItem>
                    {departureCities.map((city) => (
                      <SelectItem key={city} value={city}>
                        {city}
                      </SelectItem>
                    ))}
                  </SelectContent>
                </Select>
              </div>

              <div className="space-y-2">
                <Label>Select {transport === "FLIGHT" ? "Flight" : "Bus"}</Label>
                <Select value={selectedTransportId} onValueChange={setSelectedTransportId}>
                  <SelectTrigger>
                    <SelectValue placeholder={`Choose a ${transport.toLowerCase()}`} />
                  </SelectTrigger>
                  <SelectContent>
                    {visibleTransportOptions.length === 0 ? (
                      <div className="px-2 py-1.5 text-sm text-muted-foreground">No transport options available.</div>
                    ) : (
                      visibleTransportOptions.map((option) => (
                        <SelectItem key={option.id} value={option.id}>
                          {transport === "FLIGHT" ? option.flight_code : option.bus_code} — {option.from_city} → {option.to_city} (${Number(option.price_per_adult)}/adult, {option.seats_available} seats)
                        </SelectItem>
                      ))
                    )}
                  </SelectContent>
                </Select>
              </div>
            </>
          )}

          {Number(membership.points ?? 0) > 0 && (
            <div className="space-y-2">
              <Label>Redeem Offer (optional)</Label>
              <Select value={offerCode} onValueChange={setOfferCode}>
                <SelectTrigger>
                  <SelectValue placeholder="No offer" />
                </SelectTrigger>
                <SelectContent>
                  <SelectItem value="none">No offer</SelectItem>
                  {membership.points >= 500 && <SelectItem value="500">500 pts → $50 off</SelectItem>}
                  {membership.points >= 1000 && <SelectItem value="1000">1000 pts → 5% off</SelectItem>}
                  {membership.points >= 2000 && <SelectItem value="2000">2000 pts → 10% off</SelectItem>}
                </SelectContent>
              </Select>
            </div>
          )}

          {calculation && (
            <div className="bg-accent rounded-lg p-4 space-y-2 text-sm">
              <p className="font-semibold text-foreground">Booking Summary</p>
              <div className="flex justify-between"><span className="text-muted-foreground">Nights</span><span>{calculation.nights}</span></div>
              <div className="flex justify-between"><span className="text-muted-foreground">Passengers</span><span>{calculation.passengerTotal}</span></div>
              <div className="flex justify-between"><span className="text-muted-foreground">Base Fee</span><span>${Number(pkg.base_package_fee || 0).toFixed(2)}</span></div>
              <div className="flex justify-between"><span className="text-muted-foreground">Hotel</span><span>${calculation.hotelTotal.toFixed(2)}</span></div>
              <div className="flex justify-between"><span className="text-muted-foreground">Meals</span><span>${calculation.mealsTotal.toFixed(2)}</span></div>
              <div className="flex justify-between"><span className="text-muted-foreground">Transport</span><span>${calculation.transportTotal.toFixed(2)}</span></div>
              <div className="flex justify-between font-medium"><span>Subtotal</span><span>${calculation.subtotal.toFixed(2)}</span></div>
              {calculation.discountAmount > 0 && (
                <div className="flex justify-between text-primary"><span>Gold Discount (5%)</span><span>-${calculation.discountAmount.toFixed(2)}</span></div>
              )}
              {calculation.offerDiscountAmount > 0 && (
                <div className="flex justify-between text-primary"><span>Offer Discount</span><span>-${calculation.offerDiscountAmount.toFixed(2)}</span></div>
              )}
              <div className="flex justify-between font-bold text-lg border-t pt-2"><span>Total</span><span>${calculation.finalTotal.toFixed(2)}</span></div>
              <div className="flex justify-between text-primary"><span>Points to earn</span><span>+{calculation.pointsEarned}</span></div>
            </div>
          )}

          <Button onClick={handleBook} className="w-full" disabled={submitting || !calculation || (requiresTransport && !selectedTransportId)}>
            {submitting ? "Booking..." : "Confirm Booking"}
          </Button>
        </div>
      </DialogContent>
    </Dialog>
  );
};

export default BookingDialog;

