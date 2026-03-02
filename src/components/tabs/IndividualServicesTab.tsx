import { type SyntheticEvent, useEffect, useMemo, useState } from "react";
import { supabase } from "@/integrations/supabase/client";
import { Tabs, TabsContent, TabsList, TabsTrigger } from "@/components/ui/tabs";
import { Card, CardContent, CardHeader, CardTitle } from "@/components/ui/card";
import { Select, SelectContent, SelectItem, SelectTrigger, SelectValue } from "@/components/ui/select";
import { Input } from "@/components/ui/input";
import { Label } from "@/components/ui/label";
import { Badge } from "@/components/ui/badge";
import { Button } from "@/components/ui/button";
import { Plane, Bus, Hotel, Star } from "lucide-react";
import BookingDialog from "@/components/BookingDialog";

interface IndividualServicesTabProps {
  userId: string;
}

const FALLBACK_CITY_IMAGE = "https://images.unsplash.com/photo-1467269204594-9661b134dd2b?auto=format&fit=crop&w=1400&q=80";
const FALLBACK_FLIGHT_IMAGE = "https://images.unsplash.com/photo-1436491865332-7a61a109cc05?auto=format&fit=crop&w=1400&q=80";
const FALLBACK_BUS_IMAGE = "https://images.unsplash.com/photo-1544620347-c4fd4a3d5957?auto=format&fit=crop&w=1400&q=80";
const FALLBACK_HOTEL_IMAGE = "https://images.unsplash.com/photo-1566073771259-6a8506099945?auto=format&fit=crop&w=1400&q=80";

const getNextDay = (date: string) => {
  const base = new Date(`${date}T00:00:00`);
  base.setDate(base.getDate() + 1);
  return base.toISOString().slice(0, 10);
};

const withImageFallback = (event: SyntheticEvent<HTMLImageElement>, fallbackUrl: string) => {
  event.currentTarget.onerror = null;
  event.currentTarget.src = fallbackUrl;
};

const IndividualServicesTab = ({ userId }: IndividualServicesTabProps) => {
  const [countries, setCountries] = useState<any[]>([]);
  const [cities, setCities] = useState<any[]>([]);
  const [allCityNames, setAllCityNames] = useState<string[]>([]);
  const [selectedCountry, setSelectedCountry] = useState("");
  const [selectedCity, setSelectedCity] = useState("");
  const [cityImage, setCityImage] = useState("");

  // Flight inputs
  const [flightFromCity, setFlightFromCity] = useState("all");
  const [flightDate, setFlightDate] = useState("");
  const [flightAdults, setFlightAdults] = useState(1);
  const [flightChildren, setFlightChildren] = useState(0);
  const [flights, setFlights] = useState<any[]>([]);
  const [flightsSearched, setFlightsSearched] = useState(false);

  // Hotel inputs
  const [hotelCheckin, setHotelCheckin] = useState("");
  const [hotelCheckout, setHotelCheckout] = useState("");
  const [hotelGuests, setHotelGuests] = useState(2);
  const [hotels, setHotels] = useState<any[]>([]);
  const [hotelsSearched, setHotelsSearched] = useState(false);

  // Bus inputs
  const [busFromCity, setBusFromCity] = useState("all");
  const [busDate, setBusDate] = useState("");
  const [busAdults, setBusAdults] = useState(1);
  const [busChildren, setBusChildren] = useState(0);
  const [buses, setBuses] = useState<any[]>([]);
  const [busesSearched, setBusesSearched] = useState(false);

  const [serviceBooking, setServiceBooking] = useState<{
    type: "FLIGHT" | "BUS" | "HOTEL";
    pkg: any;
    prefillStartDate: string;
    prefillEndDate: string;
    prefillAdults: number;
    prefillChildren: number;
  } | null>(null);

  useEffect(() => {
    supabase.from("countries").select("*").order("name").then(({ data }) => {
      if (data) setCountries(data);
    });

    supabase.from("cities").select("name").order("name").then(({ data }) => {
      if (!data) return;
      const names = Array.from(new Set(data.map((city) => city.name).filter(Boolean)));
      setAllCityNames(names);
    });
  }, []);

  useEffect(() => {
    if (selectedCountry) {
      supabase.from("cities").select("*").eq("country_id", selectedCountry).order("name").then(({ data }) => {
        if (data) setCities(data);
      });
    } else {
      setCities([]);
    }
    setSelectedCity("");
  }, [selectedCountry]);

  useEffect(() => {
    if (selectedCity) {
      const city = cities.find((item) => item.id === selectedCity);
      setCityImage(city?.city_image_url || "");
    } else {
      setCityImage("");
    }
  }, [selectedCity, cities]);

  const searchFlights = async () => {
    if (!selectedCity || !flightDate) return;

    setFlightsSearched(true);

    let query = supabase
      .from("flights")
      .select("*")
      .eq("city_id", selectedCity)
      .gte("seats_available", flightAdults + flightChildren)
      .gte("depart_time", `${flightDate}T00:00:00`)
      .lte("depart_time", `${flightDate}T23:59:59`)
      .order("depart_time");

    if (flightFromCity !== "all") {
      query = query.eq("from_city", flightFromCity);
    }

    const { data } = await query;
    setFlights(data || []);
  };

  const searchHotels = async () => {
    if (!selectedCity || !hotelCheckin || !hotelCheckout) return;

    const checkin = new Date(hotelCheckin);
    const checkout = new Date(hotelCheckout);
    if (checkout <= checkin) {
      setHotelsSearched(true);
      setHotels([]);
      return;
    }

    setHotelsSearched(true);

    const { data } = await supabase
      .from("hotels")
      .select("*")
      .eq("city_id", selectedCity)
      .gte("max_guests", hotelGuests)
      .gt("available_rooms", 0)
      .order("star_rating", { ascending: false });

    setHotels(data || []);
  };

  const searchBuses = async () => {
    if (!selectedCity || !busDate) return;

    setBusesSearched(true);

    let query = supabase
      .from("buses")
      .select("*")
      .eq("city_id", selectedCity)
      .gte("seats_available", busAdults + busChildren)
      .gte("depart_time", `${busDate}T00:00:00`)
      .lte("depart_time", `${busDate}T23:59:59`)
      .order("depart_time");

    if (busFromCity !== "all") {
      query = query.eq("from_city", busFromCity);
    }

    const { data } = await query;
    setBuses(data || []);
  };

  const citySelect = (
    <div className="space-y-2">
      <Label>City *</Label>
      <Select value={selectedCity} onValueChange={setSelectedCity} disabled={!selectedCountry}>
        <SelectTrigger><SelectValue placeholder="Select city" /></SelectTrigger>
        <SelectContent>
          {cities.map((city) => <SelectItem key={city.id} value={city.id}>{city.name}</SelectItem>)}
        </SelectContent>
      </Select>
    </div>
  );

  const countrySelect = (
    <div className="space-y-2">
      <Label>Country *</Label>
      <Select value={selectedCountry} onValueChange={setSelectedCountry}>
        <SelectTrigger><SelectValue placeholder="Select country" /></SelectTrigger>
        <SelectContent>
          {countries.map((country) => <SelectItem key={country.id} value={country.id}>{country.name}</SelectItem>)}
        </SelectContent>
      </Select>
    </div>
  );

  const departureSelect = (value: string, onChange: (value: string) => void, label = "Departure City *") => (
    <div className="space-y-2">
      <Label>{label}</Label>
      <Select value={value} onValueChange={onChange}>
        <SelectTrigger><SelectValue placeholder="Choose departure city" /></SelectTrigger>
        <SelectContent>
          <SelectItem value="all">All departure cities</SelectItem>
          {allCityNames.map((cityName) => (
            <SelectItem key={cityName} value={cityName}>{cityName}</SelectItem>
          ))}
        </SelectContent>
      </Select>
    </div>
  );

  const openFlightBooking = (flight: any) => {
    if (!flightDate) return;
    setServiceBooking({
      type: "FLIGHT",
      prefillStartDate: flightDate,
      prefillEndDate: getNextDay(flightDate),
      prefillAdults: flightAdults,
      prefillChildren: flightChildren,
      pkg: {
        id: null,
        title: `Flight ${flight.flight_code}`,
        destination_city_id: selectedCity,
        includes_hotel: false,
        hotel_price_per_night: 0,
        includes_meals: false,
        meals_price_adult_per_day: 0,
        meals_price_child_per_day: 0,
        includes_round_trip: false,
        includes_transportation: true,
        transportation_base: 0,
        base_package_fee: 0,
        recommended_adults: flightAdults,
        recommended_children: flightChildren,
        _preselectedTransportType: "FLIGHT",
        _preselectedTransportId: flight.id,
        _preselectedDepartureCity: flight.from_city,
      },
    });
  };

  const openBusBooking = (bus: any) => {
    if (!busDate) return;
    setServiceBooking({
      type: "BUS",
      prefillStartDate: busDate,
      prefillEndDate: getNextDay(busDate),
      prefillAdults: busAdults,
      prefillChildren: busChildren,
      pkg: {
        id: null,
        title: `Bus ${bus.bus_code}`,
        destination_city_id: selectedCity,
        includes_hotel: false,
        hotel_price_per_night: 0,
        includes_meals: false,
        meals_price_adult_per_day: 0,
        meals_price_child_per_day: 0,
        includes_round_trip: false,
        includes_transportation: true,
        transportation_base: 0,
        base_package_fee: 0,
        recommended_adults: busAdults,
        recommended_children: busChildren,
        _preselectedTransportType: "BUS",
        _preselectedTransportId: bus.id,
        _preselectedDepartureCity: bus.from_city,
      },
    });
  };

  const openHotelBooking = (hotel: any) => {
    if (!hotelCheckin || !hotelCheckout) return;
    setServiceBooking({
      type: "HOTEL",
      prefillStartDate: hotelCheckin,
      prefillEndDate: hotelCheckout,
      prefillAdults: hotelGuests,
      prefillChildren: 0,
      pkg: {
        id: null,
        title: `Hotel ${hotel.name}`,
        destination_city_id: selectedCity,
        includes_hotel: true,
        hotel_price_per_night: hotel.price_per_night,
        includes_meals: false,
        meals_price_adult_per_day: 0,
        meals_price_child_per_day: 0,
        includes_round_trip: false,
        includes_transportation: false,
        transportation_base: 0,
        base_package_fee: 0,
        recommended_adults: hotelGuests,
        recommended_children: 0,
        _selectedHotelId: hotel.id,
        _selectedHotelRooms: hotel.available_rooms,
      },
    });
  };

  const cityHeroImage = useMemo(() => cityImage || FALLBACK_CITY_IMAGE, [cityImage]);

  return (
    <div className="space-y-6 animate-fade-in">
      <div className="relative h-48 rounded-xl overflow-hidden">
        <img
          src={cityHeroImage}
          alt="City"
          className="w-full h-full object-cover"
          onError={(event) => withImageFallback(event, FALLBACK_CITY_IMAGE)}
        />
        <div className="absolute inset-0 bg-gradient-to-t from-black/50 to-transparent" />
      </div>

      <Tabs defaultValue="flights" className="space-y-4">
        <TabsList className="grid w-full grid-cols-3">
          <TabsTrigger value="flights" className="gap-1.5"><Plane className="h-4 w-4" /><span className="hidden sm:inline">Flights</span></TabsTrigger>
          <TabsTrigger value="hotels" className="gap-1.5"><Hotel className="h-4 w-4" /><span className="hidden sm:inline">Hotels</span></TabsTrigger>
          <TabsTrigger value="buses" className="gap-1.5"><Bus className="h-4 w-4" /><span className="hidden sm:inline">Buses</span></TabsTrigger>
        </TabsList>

        <TabsContent value="flights">
          <Card className="shadow-card border-0">
            <CardHeader><CardTitle className="text-primary">Search Flights</CardTitle></CardHeader>
            <CardContent className="space-y-4">
              <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-3 gap-4">
                {departureSelect(flightFromCity, setFlightFromCity)}
                {countrySelect}
                {citySelect}
                <div className="space-y-2">
                  <Label>Date *</Label>
                  <Input type="date" value={flightDate} onChange={(event) => setFlightDate(event.target.value)} />
                </div>
                <div className="space-y-2">
                  <Label>Adults *</Label>
                  <Input type="number" min={1} value={flightAdults} onChange={(event) => setFlightAdults(Number(event.target.value))} />
                </div>
                <div className="space-y-2">
                  <Label>Children</Label>
                  <Input type="number" min={0} value={flightChildren} onChange={(event) => setFlightChildren(Number(event.target.value))} />
                </div>
              </div>
              <Button onClick={searchFlights} disabled={!selectedCity || !flightDate}>Search Flights</Button>

              {flightsSearched && (
                <div className="grid grid-cols-1 md:grid-cols-2 gap-4 mt-4">
                  {flights.length === 0 && <p className="text-muted-foreground col-span-full text-center py-6">No flights found.</p>}
                  {flights.map((flight) => {
                    const total = (Number(flight.price_per_adult) * flightAdults) + (Number(flight.price_per_child) * flightChildren);
                    return (
                      <Card key={flight.id} className="shadow-card border-0 overflow-hidden">
                        <div className="h-32 relative">
                          <img
                            src={flight.image_url || FALLBACK_FLIGHT_IMAGE}
                            alt={flight.flight_code}
                            className="w-full h-full object-cover"
                            onError={(event) => withImageFallback(event, FALLBACK_FLIGHT_IMAGE)}
                          />
                          <div className="absolute top-2 left-2">
                            <img src={flight.airline_logo_url} alt={flight.airline} className="h-8 bg-white/90 rounded px-1" onError={(e) => (e.currentTarget.style.display = "none")} />
                          </div>
                        </div>
                        <CardContent className="p-4 space-y-2">
                          <div className="flex justify-between items-center">
                            <span className="font-semibold">{flight.flight_code}</span>
                            <Badge variant="outline">{flight.airline}</Badge>
                          </div>
                          <p className="text-sm text-muted-foreground">{flight.from_city} → {flight.to_city}</p>
                          <p className="text-sm text-muted-foreground">
                            {new Date(flight.depart_time).toLocaleString()} — {new Date(flight.arrive_time).toLocaleString()}
                          </p>
                          <div className="flex justify-between text-sm">
                            <span>Adult: ${Number(flight.price_per_adult)} | Child: ${Number(flight.price_per_child)}</span>
                            <span>{flight.seats_available} seats</span>
                          </div>
                          <div className="flex justify-between items-center pt-2 border-t">
                            <span className="font-bold text-primary">Total: ${total.toFixed(2)}</span>
                            <Badge>{flight.baggage_kg}kg baggage</Badge>
                          </div>
                          <Button className="w-full" size="sm" onClick={() => openFlightBooking(flight)}>
                            Book Flight
                          </Button>
                        </CardContent>
                      </Card>
                    );
                  })}
                </div>
              )}
            </CardContent>
          </Card>
        </TabsContent>

        <TabsContent value="hotels">
          <Card className="shadow-card border-0">
            <CardHeader><CardTitle className="text-primary">Search Hotels</CardTitle></CardHeader>
            <CardContent className="space-y-4">
              <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-3 gap-4">
                {countrySelect}
                {citySelect}
                <div className="space-y-2">
                  <Label>Check-in *</Label>
                  <Input type="date" value={hotelCheckin} onChange={(event) => setHotelCheckin(event.target.value)} />
                </div>
                <div className="space-y-2">
                  <Label>Check-out *</Label>
                  <Input type="date" value={hotelCheckout} onChange={(event) => setHotelCheckout(event.target.value)} />
                </div>
                <div className="space-y-2">
                  <Label>Guests *</Label>
                  <Input type="number" min={1} value={hotelGuests} onChange={(event) => setHotelGuests(Number(event.target.value))} />
                </div>
              </div>
              <Button onClick={searchHotels} disabled={!selectedCity || !hotelCheckin || !hotelCheckout}>Search Hotels</Button>

              {hotelsSearched && (
                <div className="grid grid-cols-1 md:grid-cols-2 gap-4 mt-4">
                  {hotels.length === 0 && <p className="text-muted-foreground col-span-full text-center py-6">No hotels found.</p>}
                  {hotels.map((hotel) => {
                    const checkin = new Date(hotelCheckin);
                    const checkout = new Date(hotelCheckout);
                    const nights = Math.max(1, Math.ceil((checkout.getTime() - checkin.getTime()) / (1000 * 60 * 60 * 24)));
                    const total = Number(hotel.price_per_night) * nights;
                    return (
                      <Card key={hotel.id} className="shadow-card border-0 overflow-hidden">
                        <div className="h-32">
                          <img
                            src={hotel.image_url || FALLBACK_HOTEL_IMAGE}
                            alt={hotel.name}
                            className="w-full h-full object-cover"
                            onError={(event) => withImageFallback(event, FALLBACK_HOTEL_IMAGE)}
                          />
                        </div>
                        <CardContent className="p-4 space-y-2">
                          <div className="flex justify-between items-center">
                            <span className="font-semibold">{hotel.name}</span>
                            <div className="flex gap-0.5">
                              {Array.from({ length: hotel.star_rating }).map((_, index) => (
                                <Star key={index} className="h-3.5 w-3.5 fill-gold text-gold" />
                              ))}
                            </div>
                          </div>
                          <p className="text-sm text-muted-foreground">${Number(hotel.price_per_night)}/night · Max {hotel.max_guests} guests · {hotel.available_rooms} rooms</p>
                          <div className="flex flex-wrap gap-1">
                            {(hotel.amenities as string[])?.map((amenity: string) => (
                              <Badge key={amenity} variant="outline" className="text-xs">{amenity}</Badge>
                            ))}
                          </div>
                          <div className="flex justify-between items-center pt-2 border-t">
                            <span className="text-sm text-muted-foreground">{nights} night{nights > 1 ? "s" : ""}</span>
                            <span className="font-bold text-primary">Total: ${total.toFixed(2)}</span>
                          </div>
                          <Button className="w-full" size="sm" onClick={() => openHotelBooking(hotel)}>
                            Book Hotel
                          </Button>
                        </CardContent>
                      </Card>
                    );
                  })}
                </div>
              )}
            </CardContent>
          </Card>
        </TabsContent>

        <TabsContent value="buses">
          <Card className="shadow-card border-0">
            <CardHeader><CardTitle className="text-primary">Search Buses</CardTitle></CardHeader>
            <CardContent className="space-y-4">
              <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-3 gap-4">
                {departureSelect(busFromCity, setBusFromCity)}
                {countrySelect}
                {citySelect}
                <div className="space-y-2">
                  <Label>Date *</Label>
                  <Input type="date" value={busDate} onChange={(event) => setBusDate(event.target.value)} />
                </div>
                <div className="space-y-2">
                  <Label>Adults *</Label>
                  <Input type="number" min={1} value={busAdults} onChange={(event) => setBusAdults(Number(event.target.value))} />
                </div>
                <div className="space-y-2">
                  <Label>Children</Label>
                  <Input type="number" min={0} value={busChildren} onChange={(event) => setBusChildren(Number(event.target.value))} />
                </div>
              </div>
              <Button onClick={searchBuses} disabled={!selectedCity || !busDate}>Search Buses</Button>

              {busesSearched && (
                <div className="grid grid-cols-1 md:grid-cols-2 gap-4 mt-4">
                  {buses.length === 0 && <p className="text-muted-foreground col-span-full text-center py-6">No buses found.</p>}
                  {buses.map((bus) => {
                    const total = (Number(bus.price_per_adult) * busAdults) + (Number(bus.price_per_child) * busChildren);
                    return (
                      <Card key={bus.id} className="shadow-card border-0 overflow-hidden">
                        <div className="h-32 relative">
                          <img
                            src={bus.image_url || FALLBACK_BUS_IMAGE}
                            alt={bus.bus_code}
                            className="w-full h-full object-cover"
                            onError={(event) => withImageFallback(event, FALLBACK_BUS_IMAGE)}
                          />
                          <div className="absolute top-2 left-2">
                            <img src={bus.bus_logo_url} alt={bus.operator} className="h-8 bg-white/90 rounded px-1" onError={(e) => (e.currentTarget.style.display = "none")} />
                          </div>
                        </div>
                        <CardContent className="p-4 space-y-2">
                          <div className="flex justify-between items-center">
                            <span className="font-semibold">{bus.bus_code}</span>
                            <Badge variant="outline">{bus.operator}</Badge>
                          </div>
                          <p className="text-sm text-muted-foreground">{bus.from_city} → {bus.to_city}</p>
                          <p className="text-sm text-muted-foreground">
                            {new Date(bus.depart_time).toLocaleString()} — {new Date(bus.arrive_time).toLocaleString()}
                          </p>
                          <div className="flex justify-between text-sm">
                            <span>Adult: ${Number(bus.price_per_adult)} | Child: ${Number(bus.price_per_child)}</span>
                            <span>{bus.seats_available} seats</span>
                          </div>
                          <div className="flex justify-between items-center pt-2 border-t">
                            <span className="font-bold text-primary">Total: ${total.toFixed(2)}</span>
                          </div>
                          <Button className="w-full" size="sm" onClick={() => openBusBooking(bus)}>
                            Book Bus
                          </Button>
                        </CardContent>
                      </Card>
                    );
                  })}
                </div>
              )}
            </CardContent>
          </Card>
        </TabsContent>
      </Tabs>

      {serviceBooking && (
        <BookingDialog
          pkg={serviceBooking.pkg}
          userId={userId}
          type={serviceBooking.type}
          onClose={() => setServiceBooking(null)}
          prefillAdults={serviceBooking.prefillAdults}
          prefillChildren={serviceBooking.prefillChildren}
          prefillStartDate={serviceBooking.prefillStartDate}
          prefillEndDate={serviceBooking.prefillEndDate}
        />
      )}
    </div>
  );
};

export default IndividualServicesTab;

