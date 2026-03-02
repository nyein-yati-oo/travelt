import { useState, useEffect } from "react";
import { supabase } from "@/integrations/supabase/client";
import { Dialog, DialogContent, DialogHeader, DialogTitle } from "@/components/ui/dialog";
import { Badge } from "@/components/ui/badge";
import { Button } from "@/components/ui/button";
import { Card, CardContent } from "@/components/ui/card";
import { Hotel, Plane, Bus, MapPin, Star, Utensils, RotateCcw, Clock, Globe } from "lucide-react";

interface PackageDetailModalProps {
  pkg: any;
  onClose: () => void;
  onBook: () => void;
}

const PackageDetailModal = ({ pkg, onClose, onBook }: PackageDetailModalProps) => {
  const [hotels, setHotels] = useState<any[]>([]);
  const [places, setPlaces] = useState<any[]>([]);
  const [flights, setFlights] = useState<any[]>([]);
  const [buses, setBuses] = useState<any[]>([]);
  const [city, setCity] = useState<any>(null);
  const [routes, setRoutes] = useState<any[]>([]);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    const fetchDetails = async () => {
      setLoading(true);
      const cityId = pkg.destination_city_id;

      const [cityRes, linkedHotelsRes, linkedPlacesRes, flightsRes, busesRes, routesRes] = await Promise.all([
        supabase.from("cities").select("*, countries:country_id(name, country_image_url)").eq("id", cityId).maybeSingle(),
        // Fetch linked hotels via package_hotels join table
        supabase.from("package_hotels").select("hotel_id, hotels:hotel_id(*)").eq("package_id", pkg.id),
        // Fetch linked places via package_places join table
        supabase.from("package_places").select("place_id, places:place_id(*)").eq("package_id", pkg.id),
        supabase.from("flights").select("*").eq("city_id", cityId).limit(3),
        supabase.from("buses").select("*").eq("city_id", cityId).limit(3),
        // Fetch routes for multi-country packages
        supabase.from("package_routes").select("*, cities:city_id(name, city_image_url)").eq("package_id", pkg.id).order("day_order"),
      ]);

      setCity(cityRes.data);
      setHotels((linkedHotelsRes.data || []).map((h: any) => h.hotels).filter(Boolean));
      setPlaces((linkedPlacesRes.data || []).map((p: any) => p.places).filter(Boolean));
      setFlights(flightsRes.data || []);
      setBuses(busesRes.data || []);
      setRoutes(routesRes.data || []);
      setLoading(false);
    };
    fetchDetails();
  }, [pkg.destination_city_id, pkg.id]);

  const typeColors: Record<string, string> = {
    GROUP: "bg-ocean text-ocean-foreground",
    INDIVIDUAL: "bg-primary text-primary-foreground",
    FAMILY: "bg-gold text-gold-foreground",
    MULTI_COUNTRY: "bg-destructive text-destructive-foreground",
  };

  return (
    <Dialog open onOpenChange={() => onClose()}>
      <DialogContent className="max-w-2xl max-h-[90vh] overflow-y-auto p-0">
        {/* Hero image */}
        {city?.city_image_url && (
          <div className="relative h-48 w-full">
            <img src={city.city_image_url} alt={city.name} className="w-full h-full object-cover" />
            <div className="absolute inset-0 bg-gradient-to-t from-black/60 to-transparent" />
            <div className="absolute bottom-4 left-6 text-white">
              <h2 className="text-2xl font-bold">{pkg.title}</h2>
              <p className="text-sm opacity-90">{(city.countries as any)?.name} → {city.name}</p>
            </div>
          </div>
        )}

        <div className="p-6 space-y-6">
          {!city?.city_image_url && (
            <DialogHeader>
              <DialogTitle className="text-primary text-xl">{pkg.title}</DialogTitle>
            </DialogHeader>
          )}

          {/* Quick info */}
          <div className="flex flex-wrap gap-2">
            <span className={`text-xs px-3 py-1 rounded-full font-medium ${typeColors[pkg.package_type] || ""}`}>
              {pkg.package_type === "MULTI_COUNTRY" ? (
                <span className="flex items-center gap-1"><Globe className="h-3 w-3" />Multi-Country</span>
              ) : pkg.package_type}
            </span>
            <Badge variant="outline" className="gap-1"><Clock className="h-3 w-3" />{pkg.package_duration_nights} nights</Badge>
            {pkg.includes_hotel && <Badge variant="outline" className="gap-1"><Hotel className="h-3 w-3" />Hotel</Badge>}
            {pkg.includes_meals && <Badge variant="outline" className="gap-1"><Utensils className="h-3 w-3" />Meals</Badge>}
            {pkg.includes_transportation && <Badge variant="outline" className="gap-1"><Bus className="h-3 w-3" />Transport</Badge>}
            {pkg.includes_round_trip && <Badge variant="outline" className="gap-1"><RotateCcw className="h-3 w-3" />Round Trip</Badge>}
          </div>

          <p className="text-muted-foreground">{pkg.description}</p>

          {loading ? (
            <div className="text-center py-4 text-muted-foreground">Loading details...</div>
          ) : (
            <>
              {/* Multi-country routes */}
              {routes.length > 0 && (
                <div>
                  <h3 className="font-semibold text-foreground mb-3 flex items-center gap-2">
                    <Globe className="h-4 w-4 text-primary" /> Route Itinerary
                  </h3>
                  <div className="flex flex-wrap gap-2">
                    {routes.map((r: any) => (
                      <Badge key={r.id} variant="secondary" className="text-xs">
                        Day {r.day_order}: {(r.cities as any)?.name}
                      </Badge>
                    ))}
                  </div>
                </div>
              )}

              {/* Places to visit */}
              {places.length > 0 && (
                <div>
                  <h3 className="font-semibold text-foreground mb-2 flex items-center gap-2">
                    <MapPin className="h-4 w-4 text-primary" /> Places to Visit
                  </h3>
                  <div className="flex flex-wrap gap-2">
                    {places.map((place: any) => (
                      <Badge key={place.id} variant="secondary" className="text-xs">{place.name}</Badge>
                    ))}
                  </div>
                </div>
              )}

              {/* Hotels */}
              {hotels.length > 0 && (
                <div>
                  <h3 className="font-semibold text-foreground mb-3 flex items-center gap-2">
                    <Hotel className="h-4 w-4 text-primary" /> Included Hotels
                  </h3>
                  <div className="grid grid-cols-1 sm:grid-cols-2 gap-3">
                    {hotels.map((h: any) => (
                      <Card key={h.id} className="border-0 shadow-sm overflow-hidden">
                        <div className="h-24">
                          <img src={h.image_url || "/placeholder.svg"} alt={h.name} className="w-full h-full object-cover" />
                        </div>
                        <CardContent className="p-3">
                          <div className="flex justify-between items-start">
                            <span className="font-medium text-sm">{h.name}</span>
                            <div className="flex gap-0.5">
                              {Array.from({ length: h.star_rating }).map((_, i) => (
                                <Star key={i} className="h-3 w-3 fill-gold text-gold" />
                              ))}
                            </div>
                          </div>
                          <p className="text-xs text-muted-foreground mt-1">${Number(h.price_per_night)}/night</p>
                        </CardContent>
                      </Card>
                    ))}
                  </div>
                </div>
              )}

              {/* Flights */}
              {flights.length > 0 && (
                <div>
                  <h3 className="font-semibold text-foreground mb-3 flex items-center gap-2">
                    <Plane className="h-4 w-4 text-primary" /> Flight Options
                  </h3>
                  <div className="space-y-2">
                    {flights.map(f => (
                      <div key={f.id} className="flex items-center gap-3 p-3 rounded-lg bg-accent">
                        <div className="flex-1">
                          <div className="flex items-center gap-2">
                            <span className="font-mono text-sm font-medium">{f.flight_code}</span>
                            <Badge variant="outline" className="text-xs">{f.airline}</Badge>
                          </div>
                          <p className="text-xs text-muted-foreground">{f.from_city} → {f.to_city} · ${Number(f.price_per_adult)}/adult</p>
                        </div>
                      </div>
                    ))}
                  </div>
                </div>
              )}

              {/* Buses */}
              {buses.length > 0 && (
                <div>
                  <h3 className="font-semibold text-foreground mb-3 flex items-center gap-2">
                    <Bus className="h-4 w-4 text-primary" /> Bus Options
                  </h3>
                  <div className="space-y-2">
                    {buses.map(b => (
                      <div key={b.id} className="flex items-center gap-3 p-3 rounded-lg bg-accent">
                        <div className="flex-1">
                          <div className="flex items-center gap-2">
                            <span className="font-mono text-sm font-medium">{b.bus_code}</span>
                            <Badge variant="outline" className="text-xs">{b.operator}</Badge>
                          </div>
                          <p className="text-xs text-muted-foreground">{b.from_city} → {b.to_city} · ${Number(b.price_per_adult)}/adult</p>
                        </div>
                      </div>
                    ))}
                  </div>
                </div>
              )}
            </>
          )}

          {/* Pricing + Book */}
          <div className="flex items-center justify-between pt-4 border-t">
            <div>
              <span className="text-sm text-muted-foreground">Starting from</span>
              <p className="text-2xl font-bold text-primary">${Number(pkg.min_budget).toFixed(0)}</p>
            </div>
            <Button size="lg" onClick={onBook}>Book This Package</Button>
          </div>
        </div>
      </DialogContent>
    </Dialog>
  );
};

export default PackageDetailModal;
