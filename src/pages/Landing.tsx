import { Link } from "react-router-dom";
import { useState, useEffect } from "react";
import { useNavigate } from "react-router-dom";
import { useAuth } from "@/hooks/useAuth";
import { supabase } from "@/integrations/supabase/client";
import { Button } from "@/components/ui/button";
import { Card, CardContent } from "@/components/ui/card";
import { Plane, Hotel, MapPin, Users } from "lucide-react";
import logo from "@/assets/logo.jpg";

const services = [
  { icon: Plane, title: "Flight Bookings", desc: "Book flights to stunning destinations across Asia, America, and Europe." },
  { icon: Hotel, title: "Hotel & Packages", desc: "All-inclusive packages with hotels, meals, and transport." },
  { icon: MapPin, title: "Custom Tours", desc: "Build your own trip — choose country, city, dates, and budget." },
  { icon: Users, title: "Voyager Club", desc: "Earn points on every booking and unlock tier discounts." },
];

const Landing = () => {
  const { user, loading } = useAuth();
  const navigate = useNavigate();
  const [destinations, setDestinations] = useState<any[]>([]);

  useEffect(() => {
    if (!loading && user) navigate("/home");
  }, [user, loading, navigate]);

  useEffect(() => {
    // Fetch featured countries with images
    supabase.from("countries").select("id, name, country_image_url, slug").order("name").limit(8).then(({ data }) => {
      if (data) setDestinations(data);
    });
  }, []);

  return (
    <div className="min-h-screen bg-background">
      {/* Hero */}
      <section className="gradient-hero text-primary-foreground">
        <div className="container mx-auto px-4 py-20 text-center space-y-8">
          <div className="h-28 w-28 mx-auto rounded-full border-4 border-primary-foreground/30 overflow-hidden shadow-elevated">
            <img src={logo} alt="Wanderlust" className="h-full w-full object-cover" />
          </div>
          <h1 className="text-4xl md:text-5xl font-bold tracking-tight">
            Your Adventure Starts Here
          </h1>
          <p className="text-lg md:text-xl max-w-2xl mx-auto opacity-90">
            Discover breathtaking destinations across Myanmar, Japan, Thailand, South Korea, France, Italy, Vietnam, Malaysia, Australia, and more.
          </p>
          <div className="flex flex-col sm:flex-row gap-4 justify-center pt-4">
            <Link to="/register">
              <Button size="lg" variant="secondary" className="text-base px-8 font-semibold">
                Register
              </Button>
            </Link>
            <Link to="/login">
              <Button size="lg" className="text-base px-8 font-semibold bg-primary-foreground text-primary hover:bg-primary-foreground/90">
                Log In
              </Button>
            </Link>
          </div>
        </div>
      </section>

      {/* Featured Destinations */}
      {destinations.length > 0 && (
        <section className="container mx-auto px-4 py-16">
          <h2 className="text-3xl font-bold text-center text-primary mb-12">Featured Destinations</h2>
          <div className="grid grid-cols-2 sm:grid-cols-3 lg:grid-cols-4 gap-4">
            {destinations.map((d) => (
              <div key={d.id} className="relative group rounded-xl overflow-hidden h-48 shadow-card hover:shadow-elevated transition-shadow cursor-pointer">
                <img
                  src={d.country_image_url || "/placeholder.svg"}
                  alt={d.name}
                  className="w-full h-full object-cover group-hover:scale-105 transition-transform duration-500"
                />
                <div className="absolute inset-0 bg-gradient-to-t from-black/60 to-transparent" />
                <div className="absolute bottom-3 left-3 text-white">
                  <p className="font-semibold text-lg">{d.name}</p>
                </div>
              </div>
            ))}
          </div>
        </section>
      )}

      {/* Services */}
      <section className="container mx-auto px-4 py-16">
        <h2 className="text-3xl font-bold text-center text-primary mb-12">Our Services</h2>
        <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-6">
          {services.map((s) => (
            <Card key={s.title} className="shadow-card border-0 hover:shadow-elevated transition-shadow duration-300">
              <CardContent className="p-6 text-center space-y-4">
                <div className="w-14 h-14 rounded-full bg-accent flex items-center justify-center mx-auto">
                  <s.icon className="h-7 w-7 text-primary" />
                </div>
                <h3 className="text-lg font-semibold text-foreground">{s.title}</h3>
                <p className="text-sm text-muted-foreground">{s.desc}</p>
              </CardContent>
            </Card>
          ))}
        </div>
      </section>

      {/* Footer */}
      <footer className="border-t py-8">
        <p className="text-center text-sm text-muted-foreground">© 2026 Wanderlust Bookings. All rights reserved.</p>
      </footer>
    </div>
  );
};

export default Landing;
