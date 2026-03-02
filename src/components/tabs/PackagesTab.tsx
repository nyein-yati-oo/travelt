import { useState, useEffect } from "react";
import { supabase } from "@/integrations/supabase/client";
import { Card, CardContent, CardHeader, CardTitle } from "@/components/ui/card";
import { Select, SelectContent, SelectItem, SelectTrigger, SelectValue } from "@/components/ui/select";
import { Input } from "@/components/ui/input";
import { Label } from "@/components/ui/label";
import { Badge } from "@/components/ui/badge";
import { Button } from "@/components/ui/button";
import { Slider } from "@/components/ui/slider";
import { Hotel, Utensils, Bus, RotateCcw, Clock, Eye, Search, X, Globe } from "lucide-react";
import BookingDialog from "@/components/BookingDialog";
import PackageDetailModal from "@/components/PackageDetailModal";

interface PackagesTabProps {
  userId: string;
}

const PackagesTab = ({ userId }: PackagesTabProps) => {
  const [countries, setCountries] = useState<any[]>([]);
  const [selectedCountry, setSelectedCountry] = useState<string>("all");
  const [selectedType, setSelectedType] = useState<string>("all");
  const [searchText, setSearchText] = useState("");
  const [priceRange, setPriceRange] = useState<number[]>([0, 5000]);
  const [maxPrice, setMaxPrice] = useState(5000);
  const [durationFilter, setDurationFilter] = useState<string>("all");
  const [packages, setPackages] = useState<any[]>([]);
  const [filteredPackages, setFilteredPackages] = useState<any[]>([]);
  const [bookingPkg, setBookingPkg] = useState<any | null>(null);
  const [detailPkg, setDetailPkg] = useState<any | null>(null);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    supabase.from("countries").select("*").order("name").then(({ data }) => {
      if (data) setCountries(data);
    });
  }, []);

  // Fetch all packages once
  useEffect(() => {
    const fetchPackages = async () => {
      setLoading(true);
      const { data } = await supabase
        .from("packages")
        .select("*, cities:destination_city_id(name, city_image_url, country_id, countries:country_id(name))")
        .order("title");

      const pkgs = data || [];
      setPackages(pkgs);

      // Set max price from data
      if (pkgs.length > 0) {
        const max = Math.ceil(Math.max(...pkgs.map((p: any) => Number(p.min_budget))) / 100) * 100;
        setMaxPrice(max || 5000);
        setPriceRange([0, max || 5000]);
      }
      setLoading(false);
    };
    fetchPackages();
  }, []);

  // Client-side filtering
  useEffect(() => {
    let filtered = [...packages];

    // Country filter
    if (selectedCountry && selectedCountry !== "all") {
      filtered = filtered.filter(
        (p: any) => (p.cities as any)?.country_id === selectedCountry
      );
    }

    // Type filter
    if (selectedType && selectedType !== "all") {
      filtered = filtered.filter((p: any) => p.package_type === selectedType);
    }

    // Search text
    if (searchText.trim()) {
      const q = searchText.toLowerCase();
      filtered = filtered.filter((p: any) =>
        p.title?.toLowerCase().includes(q) ||
        p.description?.toLowerCase().includes(q) ||
        (p.cities as any)?.name?.toLowerCase().includes(q) ||
        (p.cities as any)?.countries?.name?.toLowerCase().includes(q)
      );
    }

    // Price range
    filtered = filtered.filter((p: any) => {
      const budget = Number(p.min_budget);
      return budget >= priceRange[0] && budget <= priceRange[1];
    });

    // Duration filter
    if (durationFilter && durationFilter !== "all") {
      const nights = Number(durationFilter);
      if (nights === 8) {
        filtered = filtered.filter((p: any) => p.package_duration_nights >= 8);
      } else {
        filtered = filtered.filter((p: any) => p.package_duration_nights === nights);
      }
    }

    setFilteredPackages(filtered);
  }, [packages, selectedCountry, selectedType, searchText, priceRange, durationFilter]);

  const clearFilters = () => {
    setSelectedCountry("all");
    setSelectedType("all");
    setSearchText("");
    setPriceRange([0, maxPrice]);
    setDurationFilter("all");
  };

  const hasActiveFilters = selectedCountry !== "all" || selectedType !== "all" || searchText.trim() !== "" || priceRange[0] > 0 || priceRange[1] < maxPrice || durationFilter !== "all";

  const typeColors: Record<string, string> = {
    GROUP: "bg-ocean text-ocean-foreground",
    INDIVIDUAL: "bg-primary text-primary-foreground",
    FAMILY: "bg-gold text-gold-foreground",
    MULTI_COUNTRY: "bg-destructive text-destructive-foreground",
  };

  return (
    <div className="space-y-6 animate-fade-in">
      {/* Search & Filters */}
      <Card className="shadow-card border-0">
        <CardContent className="p-4 space-y-4">
          {/* Search bar */}
          <div className="relative">
            <Search className="absolute left-3 top-1/2 -translate-y-1/2 h-4 w-4 text-muted-foreground" />
            <Input
              placeholder="Search packages, cities, or countries..."
              value={searchText}
              onChange={(e) => setSearchText(e.target.value)}
              className="pl-10"
            />
          </div>

          {/* Filter row */}
          <div className="grid grid-cols-2 sm:grid-cols-4 gap-3">
            <div className="space-y-1">
              <Label className="text-xs text-muted-foreground">Country</Label>
              <Select value={selectedCountry} onValueChange={setSelectedCountry}>
                <SelectTrigger className="h-9">
                  <SelectValue placeholder="All Countries" />
                </SelectTrigger>
                <SelectContent>
                  <SelectItem value="all">All Countries</SelectItem>
                  {countries.map((c) => (
                    <SelectItem key={c.id} value={c.id}>{c.name}</SelectItem>
                  ))}
                </SelectContent>
              </Select>
            </div>
            <div className="space-y-1">
              <Label className="text-xs text-muted-foreground">Type</Label>
              <Select value={selectedType} onValueChange={setSelectedType}>
                <SelectTrigger className="h-9">
                  <SelectValue placeholder="All Types" />
                </SelectTrigger>
                <SelectContent>
                  <SelectItem value="all">All Types</SelectItem>
                  <SelectItem value="GROUP">Group</SelectItem>
                  <SelectItem value="INDIVIDUAL">Individual</SelectItem>
                  <SelectItem value="FAMILY">Family</SelectItem>
                  <SelectItem value="MULTI_COUNTRY">Multi-Country</SelectItem>
                </SelectContent>
              </Select>
            </div>
            <div className="space-y-1">
              <Label className="text-xs text-muted-foreground">Duration</Label>
              <Select value={durationFilter} onValueChange={setDurationFilter}>
                <SelectTrigger className="h-9">
                  <SelectValue placeholder="Any Duration" />
                </SelectTrigger>
                <SelectContent>
                  <SelectItem value="all">Any Duration</SelectItem>
                  <SelectItem value="4">4 Nights</SelectItem>
                  <SelectItem value="5">5 Nights</SelectItem>
                  <SelectItem value="6">6 Nights</SelectItem>
                  <SelectItem value="7">7 Nights</SelectItem>
                  <SelectItem value="8">8+ Nights</SelectItem>
                </SelectContent>
              </Select>
            </div>
            <div className="space-y-1">
              <Label className="text-xs text-muted-foreground">
                Price: ${priceRange[0]} – ${priceRange[1]}
              </Label>
              <Slider
                value={priceRange}
                onValueChange={setPriceRange}
                min={0}
                max={maxPrice}
                step={50}
                className="mt-2"
              />
            </div>
          </div>

          {/* Active filters summary */}
          <div className="flex items-center justify-between">
            <p className="text-sm text-muted-foreground">
              {filteredPackages.length} package{filteredPackages.length !== 1 ? "s" : ""} found
            </p>
            {hasActiveFilters && (
              <Button variant="ghost" size="sm" onClick={clearFilters} className="text-xs gap-1">
                <X className="h-3 w-3" /> Clear Filters
              </Button>
            )}
          </div>
        </CardContent>
      </Card>

      {/* Package cards */}
      {loading ? (
        <div className="flex items-center justify-center py-12">
          <div className="flex flex-col items-center gap-3">
            <div className="animate-spin h-8 w-8 border-4 border-primary border-t-transparent rounded-full" />
            <p className="text-muted-foreground text-sm">Loading packages...</p>
          </div>
        </div>
      ) : (
        <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-6">
          {filteredPackages.map((pkg) => (
            <Card key={pkg.id} className="shadow-card border-0 hover:shadow-elevated transition-shadow overflow-hidden">
              {/* City image header */}
              <div className="h-36 relative">
                <img
                  src={(pkg.cities as any)?.city_image_url || "/placeholder.svg"}
                  alt={(pkg.cities as any)?.name}
                  className="w-full h-full object-cover"
                />
                <div className="absolute inset-0 bg-gradient-to-t from-black/50 to-transparent" />
                <div className="absolute bottom-2 left-3 text-white">
                  <p className="text-xs opacity-90">
                    {(pkg.cities as any)?.countries?.name} → {(pkg.cities as any)?.name}
                  </p>
                </div>
                <span className={`absolute top-2 right-2 text-xs px-2 py-1 rounded-full font-medium ${typeColors[pkg.package_type] || "bg-secondary text-secondary-foreground"}`}>
                  {pkg.package_type === "MULTI_COUNTRY" ? (
                    <span className="flex items-center gap-1"><Globe className="h-3 w-3" />Multi-Country</span>
                  ) : pkg.package_type}
                </span>
              </div>
              <CardHeader className="pb-3 pt-3">
                <CardTitle className="text-lg text-foreground">{pkg.title}</CardTitle>
              </CardHeader>
              <CardContent className="space-y-4">
                <p className="text-sm text-muted-foreground line-clamp-2">{pkg.description}</p>
                <div className="flex flex-wrap gap-2">
                  <Badge variant="outline" className="gap-1"><Clock className="h-3 w-3" />{pkg.package_duration_nights}N</Badge>
                  {pkg.includes_hotel && <Badge variant="outline" className="gap-1"><Hotel className="h-3 w-3" />Hotel</Badge>}
                  {pkg.includes_meals && <Badge variant="outline" className="gap-1"><Utensils className="h-3 w-3" />Meals</Badge>}
                  {pkg.includes_transportation && <Badge variant="outline" className="gap-1"><Bus className="h-3 w-3" />Transport</Badge>}
                  {pkg.includes_round_trip && <Badge variant="outline" className="gap-1"><RotateCcw className="h-3 w-3" />Round Trip</Badge>}
                </div>
                <div className="flex items-center justify-between pt-2">
                  <span className="text-sm text-muted-foreground">From <span className="text-foreground font-semibold">${Number(pkg.min_budget).toFixed(0)}</span></span>
                  <div className="flex gap-2">
                    <Button size="sm" variant="outline" onClick={() => setDetailPkg(pkg)}>
                      <Eye className="h-3.5 w-3.5 mr-1" />Details
                    </Button>
                    <Button size="sm" onClick={() => setBookingPkg(pkg)}>Book Now</Button>
                  </div>
                </div>
              </CardContent>
            </Card>
          ))}
          {filteredPackages.length === 0 && !loading && (
            <p className="col-span-full text-center text-muted-foreground py-12">No packages found. Try different filters.</p>
          )}
        </div>
      )}

      {detailPkg && (
        <PackageDetailModal
          pkg={detailPkg}
          onClose={() => setDetailPkg(null)}
          onBook={() => {
            setBookingPkg(detailPkg);
            setDetailPkg(null);
          }}
        />
      )}

      {bookingPkg && (
        <BookingDialog
          pkg={bookingPkg}
          userId={userId}
          type="PACKAGE"
          onClose={() => setBookingPkg(null)}
        />
      )}
    </div>
  );
};

export default PackagesTab;
