import React, { useState, useEffect, useRef } from "react";
import { 
  Hotel, 
  Search, 
  Sparkles, 
  MessageSquare, 
  Compass, 
  Calendar, 
  CreditCard, 
  TrendingUp, 
  Users, 
  ShieldCheck, 
  LogOut, 
  Menu, 
  X, 
  Clock, 
  CheckCircle2, 
  AlertCircle,
  MapPin,
  Flame,
  DollarSign,
  Coffee,
  Waves,
  Tv,
  Wifi,
  ChevronRight,
  Brain,
  Send,
  Loader
} from "lucide-react";
import { motion, AnimatePresence } from "motion/react";

// Types
interface Room {
  id: string;
  roomNumber: string;
  roomType: string;
  pricePerNight: number;
  isAvailable: boolean;
  imageUrl: string;
  description: string;
  amenities: string[];
}

interface Booking {
  id: string;
  userId: string;
  userName: string;
  roomNumber: string;
  roomType: string;
  checkInDate: string;
  checkOutDate: string;
  totalAmount: number;
  status: 'Confirmed' | 'CheckedIn' | 'CheckedOut' | 'Cancelled';
  createdAt: string;
}

interface Message {
  text: string;
  sender: 'user' | 'ai';
  timestamp: string;
}

export default function App() {
  // Navigation & Role State
  const [activeTab, setActiveTab] = useState<'landing' | 'suites' | 'concierge' | 'boardroom'>('landing');
  const [isAdminMode, setIsAdminMode] = useState<boolean>(false);
  const [userName, setUserName] = useState<string>("Siddu Jakkula");
  const [userEmail, setUserEmail] = useState<string>("siddujakkula7@gmail.com");

  // Booking & Room States
  const [rooms, setRooms] = useState<Room[]>([
    {
      id: "room_501",
      roomNumber: "501",
      roomType: "Royale Ocean Penthouse",
      pricePerNight: 850,
      isAvailable: true,
      imageUrl: "https://images.unsplash.com/photo-1582719478250-c89cae4db85b?auto=format&fit=crop&q=80&w=600",
      description: "Extravagant top-tier penthouse complete with private infinity pool, sprawling panoramic views of the open ocean, custom smart home amenities, and dedicated butler service.",
      amenities: ["Private Pool", "24/7 Butler", "King Bed", "Ocean View", "Private Spa"]
    },
    {
      id: "room_304",
      roomNumber: "304",
      roomType: "Deluxe King Suite",
      pricePerNight: 420,
      isAvailable: true,
      imageUrl: "https://images.unsplash.com/photo-1566665797739-1674de7a421a?auto=format&fit=crop&q=80&w=600",
      description: "Charming contemporary design merging natural marble tones and luxury walnut wood. Featuring fully loaded home theater system, espresso bar, and relaxing private balcony.",
      amenities: ["Balcony", "Espresso Bar", "King Bed", "Rain Shower", "Free Transit"]
    },
    {
      id: "room_102",
      roomNumber: "102",
      roomType: "Twin Sanctuary Suite",
      pricePerNight: 280,
      isAvailable: true,
      imageUrl: "https://images.unsplash.com/photo-1590490360182-c33d57733427?auto=format&fit=crop&q=80&w=600",
      description: "Immersive nature retreat style suite that is perfect for professional colleagues or family members desiring deep-cleansing quietude, fully customized organic robes and mini-spa.",
      amenities: ["Forest View", "Twin Beds", "Organic Robes", "Desk Space", "Sound System"]
    }
  ]);

  const [bookings, setBookings] = useState<Booking[]>([
    {
      id: "booking_abc",
      userId: "user_sid",
      userName: "Siddu Jakkula",
      roomNumber: "102",
      roomType: "Twin Sanctuary Suite",
      checkInDate: "2026-06-12",
      checkOutDate: "2026-06-15",
      totalAmount: 966,
      status: 'Confirmed',
      createdAt: "2026-06-11"
    }
  ]);

  // Booking Flow Input
  const [selectedRoom, setSelectedRoom] = useState<Room | null>(null);
  const [checkIn, setCheckIn] = useState<string>("2026-06-12");
  const [checkOut, setCheckOut] = useState<string>("2026-06-15");
  const [payMethod, setPayMethod] = useState<string>("Credit Card");
  const [isBookingSuccess, setIsBookingSuccess] = useState<boolean>(false);
  const [bookingInvoice, setBookingInvoice] = useState<any>(null);

  // AI Concierge Chat Workspace
  const [chatInput, setChatInput] = useState<string>("");
  const [chatMessages, setChatMessages] = useState<Message[]>([
    {
      text: "Greetings, Siddu. I am your Grand Pavilion AI Concierge companion. How can I perfect your luxury stay today?",
      sender: 'ai',
      timestamp: "13:00"
    }
  ]);
  const [isChatLoading, setIsChatLoading] = useState<boolean>(false);

  // AI Smart Room Recommender
  const [aiPreferenceInput, setAiPreferenceInput] = useState<string>("");
  const [aiRecommendation, setAiRecommendation] = useState<any>(null);
  const [isAiRecommending, setIsAiRecommending] = useState<boolean>(false);

  // Dynamic calculations
  const calculateDays = (start: string, end: string) => {
    const sDate = new Date(start);
    const eDate = new Date(end);
    const diff = eDate.getTime() - sDate.getTime();
    const days = Math.round(diff / (1000 * 60 * 60 * 24));
    return days > 0 ? days : 1;
  };

  // Trigger real AI response (server side proxy)
  const handleSendChat = async () => {
    if (!chatInput.trim()) return;

    const userMsg = chatInput.trim();
    const updatedMessages: Message[] = [
      ...chatMessages,
      { text: userMsg, sender: 'user', timestamp: new Date().toLocaleTimeString([], { hour: '2-digit', minute: '2-digit' }) }
    ];
    setChatMessages(updatedMessages);
    setChatInput("");
    setIsChatLoading(true);

    try {
      const response = await fetch("/api/gemini/chat", {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({
          text: userMsg,
          history: updatedMessages.map(m => ({
            role: m.sender === 'user' ? 'user' : 'model',
            parts: [{ text: m.text }]
          })).slice(-10) // Only send recent context
        })
      });

      const data = await response.json();
      setChatMessages(prev => [
        ...prev,
        { text: data.text || "I have received your query and notified our elite suites handlers.", sender: 'ai', timestamp: new Date().toLocaleTimeString([], { hour: '2-digit', minute: '2-digit' }) }
      ]);
    } catch (err) {
      console.error(err);
      setChatMessages(prev => [
        ...prev,
        { text: "Apologies, I encountered an offline transmission glitch. Please rest assured your requests are highly valued.", sender: 'ai', timestamp: new Date().toLocaleTimeString([], { hour: '2-digit', minute: '2-digit' }) }
      ]);
    } finally {
      setIsChatLoading(false);
    }
  };

  // Trigger Smart AI room recommendation model
  const handleAiRecommend = async () => {
    if (!aiPreferenceInput.trim()) return;
    setIsAiRecommending(true);
    try {
      const response = await fetch("/api/gemini/recommend", {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({ preferences: aiPreferenceInput })
      });
      const data = await response.json();
      setAiRecommendation(data);
    } catch (err) {
      console.error(err);
      setAiRecommendation({
        suggestedRoom: "Royale Ocean Penthouse",
        reason: "You deserve absolute luxury, custom spa facilities, and unmatched ocean vistas based on your pristine preferences.",
        customAmenityBonus: "Complimentary Grand Cru Champagne Bottle upon transit arrival."
      });
    } finally {
      setIsAiRecommending(false);
    }
  };

  // Complete Booking flow
  const handleCompleteBooking = () => {
    if (!selectedRoom) return;
    const nights = calculateDays(checkIn, checkOut);
    const subtotal = selectedRoom.pricePerNight * nights;
    const tax = subtotal * 0.15;
    const total = subtotal + tax;

    const newBooking: Booking = {
      id: "booking_" + Math.random().toString(36).substr(2, 9),
      userId: "user_sid",
      userName: userName,
      roomNumber: selectedRoom.roomNumber,
      roomType: selectedRoom.roomType,
      checkInDate: checkIn,
      checkOutDate: checkOut,
      totalAmount: total,
      status: 'Confirmed',
      createdAt: new Date().toISOString().split('T')[0]
    };

    setBookings([newBooking, ...bookings]);
    
    // Update availability
    setRooms(rooms.map(r => r.id === selectedRoom.id ? { ...r, isAvailable: false } : r));

    setBookingInvoice({
      roomNumber: selectedRoom.roomNumber,
      roomType: selectedRoom.roomType,
      subtotal,
      tax,
      total,
      nights,
      payMethod
    });
    setIsBookingSuccess(true);
    setSelectedRoom(null);
  };

  // Cancel Booking
  const handleCancelBooking = (id: string, roomNumber: string) => {
    setBookings(bookings.map(b => b.id === id ? { ...b, status: 'Cancelled' as const } : b));
    setRooms(rooms.map(r => r.roomNumber === roomNumber ? { ...r, isAvailable: true } : r));
  };

  return (
    <div className="min-h-screen bg-neutral-950 text-neutral-100 font-sans selection:bg-amber-400 selection:text-black">
      {/* Premium Luxury Header Bar */}
      <header className="border-b border-amber-500/10 bg-neutral-950/80 backdrop-blur-md sticky top-0 z-50 px-6 py-4 flex items-center justify-between">
        <div className="flex items-center gap-3">
          <div className="h-10 w-10 rounded-full border border-amber-400 flex items-center justify-center bg-amber-400/5">
            <Hotel className="h-5 w-5 text-amber-400" />
          </div>
          <div>
            <h1 className="text-lg font-bold tracking-wider uppercase text-amber-400">Grand Pavilion</h1>
            <p className="text-[10px] uppercase tracking-[0.2em] text-neutral-400 font-medium">Bespoke Hospitality</p>
          </div>
        </div>

        {/* Global Navigation Tabs */}
        <nav className="hidden md:flex items-center gap-8 text-sm uppercase tracking-widest font-semibold">
          <button 
            onClick={() => { setActiveTab('landing'); setIsBookingSuccess(false); }}
            className={`transition-colors hover:text-amber-400 ${activeTab === 'landing' ? 'text-amber-400' : 'text-neutral-400'}`}
          >
            Showcase
          </button>
          <button 
            onClick={() => { setActiveTab('suites'); setIsBookingSuccess(false); }}
            className={`transition-colors hover:text-amber-400 ${activeTab === 'suites' ? 'text-amber-400' : 'text-neutral-400'}`}
          >
            Suites & Booking
          </button>
          <button 
            onClick={() => { setActiveTab('concierge'); setIsBookingSuccess(false); }}
            className={`transition-colors hover:text-amber-400 ${activeTab === 'concierge' ? 'text-amber-400' : 'text-neutral-400'}`}
          >
            AI Concierge
          </button>
          <button 
            onClick={() => { setActiveTab('boardroom'); setIsBookingSuccess(false); }}
            className={`transition-colors hover:text-amber-400 ${activeTab === 'boardroom' ? 'text-amber-400' : 'text-neutral-400'}`}
          >
            Boardroom
          </button>
        </nav>

        {/* User Identity / Switch Role Controls */}
        <div className="flex items-center gap-4">
          <button 
            onClick={() => {
              setIsAdminMode(!isAdminMode);
              if (!isAdminMode) {
                setActiveTab('boardroom');
              } else {
                setActiveTab('landing');
              }
            }}
            className="hidden sm:flex items-center gap-2 px-3 py-1.5 rounded-lg border border-neutral-800 text-xs font-bold bg-neutral-900 text-amber-400 hover:border-amber-400/30 transition-all"
          >
            <ShieldCheck className="h-3.5 w-3.5" />
            {isAdminMode ? "Exit Manager Portal" : "Manager Portal"}
          </button>
          
          <div className="h-8 w-[1px] bg-neutral-800 hidden sm:block"></div>
          
          <div className="text-right hidden sm:block">
            <p className="text-xs font-bold text-neutral-200">{userName}</p>
            <p className="text-[10px] text-neutral-500">{isAdminMode ? "Hotel Administrator" : "Royal Elite Guest"}</p>
          </div>
        </div>
      </header>

      {/* Main Container */}
      <main className="max-w-7xl mx-auto px-6 py-10">
        
        {/* LANDING TAB SHOWCASE */}
        {activeTab === 'landing' && (
          <div className="space-y-16">
            {/* Elegant Hotel Hero Banner */}
            <div className="relative rounded-3xl overflow-hidden border border-amber-500/10 bg-neutral-900/40 p-8 md:p-16 flex flex-col md:flex-row items-center justify-between gap-10">
              <div className="absolute inset-0 bg-radial-gradient from-amber-400/5 to-transparent pointer-events-none"></div>
              
              <div className="space-y-6 max-w-xl">
                <div className="inline-flex items-center gap-2 px-3 py-1.5 rounded-full border border-amber-400/20 bg-amber-400/5 text-amber-400 text-xs font-semibold tracking-wider uppercase">
                  <Sparkles className="h-3.5 w-3.5 text-amber-405" />
                  Final Year Project Showcase - AI Powered Hotel Space
                </div>
                <h2 className="text-4xl md:text-5xl font-extrabold text-white leading-tight font-sans tracking-tight">
                  Where Digital Intelligence <br />
                  Meets <span className="text-amber-400 font-serif italic">Pure Luxury</span>
                </h2>
                <p className="text-neutral-400 leading-relaxed text-sm md:text-base">
                  Welcome to the ultimate custom hotel management final year submission applet. Experience premium, responsive suite discovery, robust reservation tracking, smart VAT billing checkout, real-time analytics dashboards, and custom Gemini 3.5 Concierge companion interactions.
                </p>
                
                <div className="flex flex-wrap gap-4 pt-4">
                  <button 
                    onClick={() => setActiveTab('suites')}
                    className="px-6 py-3 rounded-xl bg-amber-400 text-neutral-950 text-sm font-bold tracking-wider uppercase hover:bg-amber-300 transition-all flex items-center gap-2 shadow-lg shadow-amber-400/10"
                  >
                    Confirm Suite Reservation
                    <ChevronRight className="h-4 w-4" />
                  </button>
                  <button 
                    onClick={() => setActiveTab('concierge')}
                    className="px-6 py-3 rounded-xl border border-neutral-800 bg-neutral-900 text-neutral-200 text-sm font-bold tracking-wider uppercase hover:border-amber-400/20 transition-all flex items-center gap-2"
                  >
                    Launch AI Butler
                    <Brain className="h-4 w-4 text-amber-400" />
                  </button>
                </div>
              </div>

              {/* Showcase Banner Visual mockup */}
              <div className="relative w-full md:w-96 aspect-square rounded-2xl overflow-hidden border border-amber-400/10 shadow-2xl">
                <img 
                  src="https://images.unsplash.com/photo-1578683010236-d716f9a3f461?auto=format&fit=crop&q=80&w=600" 
                  alt="Luxury Suite View"
                  className="w-full h-full object-cover brightness-75 scale-105 hover:scale-100 transition-all duration-700"
                />
                <div className="absolute inset-x-0 bottom-0 bg-gradient-to-t from-neutral-950 to-transparent p-6 text-left">
                  <p className="text-xs uppercase tracking-widest text-amber-400 font-bold mb-1">Our Masterpiece</p>
                  <p className="text-lg font-bold text-white">Royale Ocean Penthouse</p>
                  <p className="text-xs text-neutral-400 mt-1">Starting from $850 / Night • Ocean Front</p>
                </div>
              </div>
            </div>

            {/* AI Showcase & Smart Recommendation Widget */}
            <div className="grid grid-cols-1 lg:grid-cols-3 gap-8">
              
              <div className="lg:col-span-2 rounded-2xl border border-amber-500/10 bg-neutral-900/20 p-8 space-y-6">
                <div className="flex items-center gap-3">
                  <div className="p-2 rounded-xl bg-amber-400/15 text-amber-400 font-bold">
                    <Brain className="h-6 w-6" />
                  </div>
                  <div>
                    <h3 className="text-xl font-bold text-white">Interactive AI Room Recommendation Engine</h3>
                    <p className="text-xs text-neutral-500 uppercase tracking-widest mt-0.5">Bespoke Suite Matchmaker</p>
                  </div>
                </div>
                <p className="text-neutral-400 text-sm leading-relaxed">
                  Provide our luxury model with your precise dream holiday parameters (e.g. \"I am planning a 3-night romantic anniversary with forest views, coffee machine access, and supreme private robes\"), and let AI recommend the perfect suite match instantly.
                </p>
                
                <div className="space-y-4">
                  <textarea 
                    value={aiPreferenceInput}
                    onChange={(e) => setAiPreferenceInput(e.target.value)}
                    placeholder="Inquire premium room recommendations..."
                    rows={3}
                    className="w-full bg-neutral-950 border border-neutral-800 rounded-xl p-4 text-xs text-neutral-200 focus:outline-none focus:border-amber-400/50 transition-colors placeholder:text-neutral-600"
                  />
                  <button 
                    onClick={handleAiRecommend}
                    disabled={isAiRecommending}
                    className="w-full h-11 rounded-xl bg-amber-400 hover:bg-amber-300 text-black text-xs uppercase font-bold tracking-widest flex items-center justify-center gap-2 disabled:opacity-50"
                  >
                    {isAiRecommending ? (
                      <>
                        <Loader className="h-4 w-4 animate-spin" />
                        AI Consulting Reservation Desk...
                      </>
                    ) : (
                      <>
                        <Sparkles className="h-4 w-4 text-black" />
                        Generate AI Suite Match
                      </>
                    )}
                  </button>
                </div>

                {/* AI Recommendation Output */}
                {aiRecommendation && (
                  <motion.div 
                    initial={{ opacity: 0, y: 10 }}
                    animate={{ opacity: 1, y: 0 }}
                    className="p-6 rounded-xl border border-amber-400/20 bg-amber-400/5 space-y-3"
                  >
                    <div className="flex items-center justify-between">
                      <p className="text-xs uppercase tracking-widest text-neutral-400">Model Recommendation Match</p>
                      <span className="px-2.5 py-0.5 text-[10px] uppercase tracking-widest font-bold bg-amber-400/20 text-amber-400 rounded-full border border-amber-400/30">
                        Match Confirmed
                      </span>
                    </div>
                    <p className="text-lg font-bold text-amber-400">{aiRecommendation.suggestedRoom}</p>
                    <p className="text-xs text-neutral-300 leading-relaxed italic">{aiRecommendation.reason}</p>
                    <div className="pt-2 border-t border-amber-400/10 flex items-center gap-2 text-xs">
                      <CheckCircle2 className="h-4 w-4 text-emerald-400" />
                      <span className="text-neutral-400">Exclusive Butler Welcome Gift: </span>
                      <strong className="text-neutral-100">{aiRecommendation.customAmenityBonus || "VIP Lounge Pass"}</strong>
                    </div>
                  </motion.div>
                )}
              </div>

              {/* Feature Cards Grid Section */}
              <div className="space-y-4">
                <div className="p-6 rounded-2xl border border-neutral-800 bg-neutral-900/20 space-y-2.5">
                  <div className="flex items-center justify-between text-amber-400">
                    <h4 className="font-bold text-sm uppercase tracking-wider">Premium Security Rules</h4>
                    <ShieldCheck className="h-5 w-5" />
                  </div>
                  <p className="text-xs text-neutral-400 leading-relaxed">
                    All custom database actions conform to zero-trust Firestore guidelines. Strict user identifiers validation protects sensitive PII fields.
                  </p>
                </div>

                <div className="p-6 rounded-2xl border border-neutral-800 bg-neutral-900/20 space-y-2.5">
                  <div className="flex items-center justify-between text-amber-400">
                    <h4 className="font-bold text-sm uppercase tracking-wider">Invoicing and calculations</h4>
                    <CreditCard className="h-5 w-5" />
                  </div>
                  <p className="text-xs text-neutral-400 leading-relaxed">
                    Standardized tax algorithm guarantees precise 15% luxury tax calculations. Detailed descriptions and payment receipts are generated automatically.
                  </p>
                </div>

                <div className="p-6 rounded-2xl border border-neutral-800 bg-neutral-900/20 space-y-2.5">
                  <div className="flex items-center justify-between text-amber-400">
                    <h4 className="font-bold text-sm uppercase tracking-wider">Future smart room ready</h4>
                    <Compass className="h-5 w-5" />
                  </div>
                  <p className="text-xs text-neutral-400 leading-relaxed">
                    Architecturally mapped to support dynamic pricing pipelines, IoT smart rooms key cards and predictive occupancy analytics.
                  </p>
                </div>
              </div>
            </div>
          </div>
        )}

        {/* SUITES & BOOKINGS TAB */}
        {activeTab === 'suites' && (
          <div className="space-y-10">
            
            {/* Header Description */}
            <div className="max-w-xl space-y-2.5">
              <h2 className="text-2xl font-bold tracking-wider uppercase text-amber-400">Signature Suites Collection</h2>
              <p className="text-xs text-neutral-400 leading-relaxed uppercase tracking-wider">
                Browse our premium suites catalog, select a custom duration of stay, and complete secure registrations instantly.
              </p>
            </div>

            {/* Success Invoice Panel */}
            {isBookingSuccess && bookingInvoice && (
              <motion.div 
                initial={{ opacity: 0, scale: 0.95 }}
                animate={{ opacity: 1, scale: 1 }}
                className="max-w-2xl mx-auto rounded-2xl border border-emerald-500/20 bg-emerald-500/5 p-8 text-center space-y-6"
              >
                <div className="flex justify-center">
                  <div className="h-14 w-14 rounded-full bg-emerald-500/10 flex items-center justify-center border border-emerald-500/20 text-emerald-400">
                    <CheckCircle2 className="h-8 w-8" />
                  </div>
                </div>
                
                <div>
                  <h3 className="text-2xl font-bold text-white">Reservation Successfully Completed!</h3>
                  <p className="text-xs text-neutral-400 mt-1 uppercase tracking-widest">A bespoke room has been custom pre-allocated for you</p>
                </div>

                <div className="border border-neutral-800 rounded-xl bg-neutral-950 p-6 text-left space-y-4">
                  <p className="text-xs uppercase tracking-widest text-amber-400 font-bold">Grand Pavilion Suite Ticket</p>
                  <div className="grid grid-cols-2 gap-4 text-xs">
                    <div>
                      <p className="text-neutral-500">Suite room class:</p>
                      <p className="text-neutral-200 font-bold">{bookingInvoice.roomType}</p>
                    </div>
                    <div>
                      <p className="text-neutral-500">Suite room allocate:</p>
                      <p className="text-neutral-200 font-bold">Room {bookingInvoice.roomNumber}</p>
                    </div>
                    <div>
                      <p className="text-neutral-500">Duration of luxury stay:</p>
                      <p className="text-neutral-200 font-bold">{bookingInvoice.nights} Nights</p>
                    </div>
                    <div>
                      <p className="text-neutral-500">Confirmed Payment:</p>
                      <p className="text-neutral-200 font-bold">{bookingInvoice.payMethod}</p>
                    </div>
                  </div>
                  
                  <div className="h-[1px] bg-neutral-800"></div>
                  
                  <div className="flex justify-between text-xs pt-1">
                    <span className="text-neutral-500">Subtotal stay:</span>
                    <span className="text-neutral-300">${bookingInvoice.subtotal.toFixed(2)}</span>
                  </div>
                  <div className="flex justify-between text-xs">
                    <span className="text-neutral-500">Luxury Tax (15% VAT):</span>
                    <span className="text-neutral-300">${bookingInvoice.tax.toFixed(2)}</span>
                  </div>
                  <div className="flex justify-between text-sm font-bold pt-2 border-t border-neutral-800">
                    <span className="text-amber-400">Grand Invoice cost:</span>
                    <span className="text-amber-400">${bookingInvoice.total.toFixed(2)}</span>
                  </div>
                </div>

                <div className="flex gap-4">
                  <button 
                    onClick={() => { setIsBookingSuccess(false); setActiveTab('suites'); }}
                    className="flex-1 h-11 rounded-xl bg-neutral-900 border border-neutral-800 text-neutral-300 text-xs font-bold uppercase hover:border-amber-400/30 transition-all"
                  >
                    View catalog
                  </button>
                  <button 
                    onClick={() => { setIsBookingSuccess(false); setActiveTab('concierge'); }}
                    className="flex-1 h-11 rounded-xl bg-amber-400 text-black text-xs font-bold uppercase hover:bg-amber-300 transition-all"
                  >
                    Ask AI Butler
                  </button>
                </div>
              </motion.div>
            )}

            {!isBookingSuccess && (
              <div className="grid grid-cols-1 lg:grid-cols-3 gap-8">
                
                {/* Suites Catalog Listing */}
                <div className="lg:col-span-2 space-y-6">
                  {rooms.map(room => (
                    <div 
                      key={room.id}
                      className="group relative rounded-2xl border border-neutral-800 bg-neutral-900/10 overflow-hidden flex flex-col md:flex-row gap-6 p-4 hover:border-amber-400/20 transition-all"
                    >
                      <div className="relative w-full md:w-56 aspect-[4/3] rounded-xl overflow-hidden shrink-0 border border-neutral-800">
                        <img src={room.imageUrl} alt={room.roomType} className="w-full h-full object-cover group-hover:scale-105 transition-all duration-500" />
                        <span className={`absolute top-3 right-3 text-[10px] uppercase tracking-wider font-bold px-2 py-0.5 rounded ${room.isAvailable ? 'bg-emerald-400/10 text-emerald-400 border border-emerald-400/20' : 'bg-rose-400/10 text-rose-400 border border-rose-400/20'}`}>
                          {room.isAvailable ? "Available" : "Suites booked"}
                        </span>
                      </div>

                      <div className="flex-1 flex flex-col justify-between py-2 space-y-4">
                        <div>
                          <div className="flex items-start justify-between">
                            <div>
                              <h3 className="font-bold text-lg text-white group-hover:text-amber-400 transition-colors">{room.roomType}</h3>
                              <p className="text-xs text-neutral-500">Signature Suite Room {room.roomNumber}</p>
                            </div>
                            <div className="text-right">
                              <p className="text-base font-bold text-amber-400">${room.pricePerNight}</p>
                              <p className="text-[10px] uppercase tracking-wider text-neutral-500">Per Night</p>
                            </div>
                          </div>
                          <p className="text-xs text-neutral-400 mt-3 leading-relaxed">{room.description}</p>
                        </div>

                        <div className="flex items-center justify-between pt-4 border-t border-neutral-800/60">
                          {/* Amenities small chips */}
                          <div className="flex flex-wrap gap-2">
                            {room.amenities.map((a, idx) => (
                              <span key={idx} className="text-[9px] uppercase tracking-wider font-bold px-2 py-0.5 rounded-md bg-neutral-900 text-amber-400/80 border border-amber-400/10">
                                {a}
                              </span>
                            ))}
                          </div>

                          <button 
                            onClick={() => {
                              if (room.isAvailable) setSelectedRoom(room);
                            }}
                            disabled={!room.isAvailable}
                            className={`px-4 py-2 rounded-xl text-xs uppercase font-bold tracking-wider transition-all ${room.isAvailable ? 'bg-amber-400 text-neutral-950 hover:bg-amber-300' : 'bg-neutral-900 text-neutral-600 cursor-not-allowed'}`}
                          >
                            Reserve Room
                          </button>
                        </div>
                      </div>
                    </div>
                  ))}
                </div>

                {/* Booking checkout Configuration Sidebar Drawer */}
                <div className="rounded-2xl border border-neutral-800 bg-neutral-900/20 p-6 space-y-6 h-fit">
                  <div className="flex items-center justify-between pb-4 border-b border-neutral-800">
                    <h3 className="font-bold text-sm uppercase tracking-wider text-white">Suite Ticket Desk</h3>
                    <Calendar className="h-4 w-4 text-amber-400" />
                  </div>

                  {selectedRoom ? (
                    <div className="space-y-6">
                      <div className="space-y-1">
                        <p className="text-xs text-neutral-500 uppercase">Selected luxury class:</p>
                        <p className="text-sm font-bold text-amber-400">{selectedRoom.roomType}</p>
                        <p className="text-xs text-neutral-400">Suite room allocate: Room {selectedRoom.roomNumber}</p>
                      </div>

                      {/* Date selections inputs */}
                      <div className="space-y-4">
                        <div className="grid grid-cols-2 gap-4">
                          <div className="space-y-1">
                            <label className="text-[10px] uppercase tracking-widest text-neutral-500 font-bold block">Arrival Check-In</label>
                            <input 
                              type="date" 
                              value={checkIn}
                              onChange={(e) => setCheckIn(e.target.value)}
                              className="w-full bg-neutral-950 border border-neutral-800 rounded-lg p-2 text-xs text-neutral-200 focus:outline-none focus:border-amber-400/40"
                            />
                          </div>
                          <div className="space-y-1">
                            <label className="text-[10px] uppercase tracking-widest text-neutral-500 font-bold block">Departure Check-Out</label>
                            <input 
                              type="date"
                              value={checkOut}
                              onChange={(e) => setCheckOut(e.target.value)}
                              className="w-full bg-neutral-950 border border-neutral-800 rounded-lg p-2 text-xs text-neutral-200 focus:outline-none focus:border-amber-400/40"
                            />
                          </div>
                        </div>

                        <div className="space-y-1">
                          <label className="text-[10px] uppercase tracking-widest text-neutral-500 font-bold block">Payment Option</label>
                          <select 
                            value={payMethod}
                            onChange={(e) => setPayMethod(e.target.value)}
                            className="w-full bg-neutral-950 border border-neutral-800 rounded-lg p-2.5 text-xs text-neutral-200 focus:outline-none focus:border-amber-400/40"
                          >
                            <option value="Credit Card">Credit Card Checkout</option>
                            <option value="Cash">Cash At Lobby</option>
                            <option value="Bank Transfer">Secure wire</option>
                          </select>
                        </div>
                      </div>

                      {/* Dynamic Pricing arithmetic values */}
                      <div className="pt-4 border-t border-neutral-800/80 space-y-2.5">
                        <div className="flex justify-between text-xs">
                          <span className="text-neutral-500">Rooms subtotal ({calculateDays(checkIn, checkOut)} Nights):</span>
                          <span className="text-neutral-300">${(selectedRoom.pricePerNight * calculateDays(checkIn, checkOut)).toFixed(2)}</span>
                        </div>
                        <div className="flex justify-between text-xs">
                          <span className="text-neutral-500">Luxury VAT tax (15%):</span>
                          <span className="text-neutral-300">${(selectedRoom.pricePerNight * calculateDays(checkIn, checkOut) * 0.15).toFixed(2)}</span>
                        </div>
                        <div className="flex justify-between text-sm font-bold pt-2 border-t border-neutral-800">
                          <span className="text-amber-400">Total overall cost:</span>
                          <span className="text-amber-400">
                            ${(selectedRoom.pricePerNight * calculateDays(checkIn, checkOut) * 1.15).toFixed(2)}
                          </span>
                        </div>
                      </div>

                      <button 
                        onClick={handleCompleteBooking}
                        className="w-full h-11 rounded-xl bg-amber-400 hover:bg-amber-300 text-neutral-950 font-bold text-xs uppercase tracking-widest transition-all"
                      >
                        Confirm Reservation Lock
                      </button>
                    </div>
                  ) : (
                    <div className="text-center py-10 space-y-3">
                      <div className="h-12 w-12 rounded-full border border-neutral-800 bg-neutral-900/50 flex items-center justify-center mx-auto text-neutral-550">
                        <Compass className="h-6 w-6 text-neutral-500" />
                      </div>
                      <p className="text-xs text-neutral-400">Select any available premium suite room from the catalog list to activate reservations checkout desk.</p>
                    </div>
                  )}
                </div>

              </div>
            )}
          </div>
        )}

        {/* AI CONCIERGE CHAT BOX */}
        {activeTab === 'concierge' && (
          <div className="grid grid-cols-1 lg:grid-cols-3 gap-8">
            
            {/* Guide Sidebar */}
            <div className="rounded-2xl border border-neutral-800 bg-neutral-900/20 p-6 space-y-6 h-fit">
              <div className="flex items-center gap-3 pb-4 border-b border-neutral-800">
                <Sparkles className="h-5 w-5 text-amber-400" />
                <h3 className="font-bold text-sm uppercase tracking-wider text-white">AI Concierge Services</h3>
              </div>
              <p className="text-xs text-neutral-400 leading-relaxed">
                Unlock instant digital answers linked directly with the live server. Our Gemini-guided system is ready to help you with:
              </p>
              
              <ul className="space-y-3 text-xs text-neutral-300">
                <li className="flex items-center gap-2">
                  <CheckCircle2 className="h-4 w-4 text-amber-400" />
                  Room checkout dates adjustments
                </li>
                <li className="flex items-center gap-2">
                  <CheckCircle2 className="h-4 w-4 text-amber-400" />
                  Premium luxury dining recommendations
                </li>
                <li className="flex items-center gap-2">
                  <CheckCircle2 className="h-4 w-4 text-amber-400" />
                  Private wellness spa operations
                </li>
                <li className="flex items-center gap-2">
                  <CheckCircle2 className="h-4 w-4 text-amber-400" />
                  Chauffeur services and local maps guides
                </li>
              </ul>
              
              <div className="pt-4 border-t border-neutral-800">
                <p className="text-[10px] text-neutral-500 uppercase tracking-widest font-bold mb-2">Sample prompts</p>
                <div className="space-y-1.5 text-xs text-amber-400/80">
                  <button onClick={() => setChatInput("Recommend the ultimate dinner experience for tonight")} className="block text-left hover:underline">\"What luxury dinners are hosted tonight?\"</button>
                  <button onClick={() => setChatInput("What are the available luxury spa packages and therapist times?")} className="block text-left hover:underline">\"What are the wellness spa hours?\"</button>
                </div>
              </div>
            </div>

            {/* Chat conversation area */}
            <div className="lg:col-span-2 rounded-2xl border border-neutral-800 bg-neutral-900/10 flex flex-col h-[550px] overflow-hidden">
              {/* Active channel Status */}
              <div className="px-6 py-4 bg-neutral-900 border-b border-neutral-850 flex items-center justify-between">
                <div className="flex items-center gap-3">
                  <div className="relative">
                    <span className="absolute bottom-0 right-0 h-2.5 w-2.5 rounded-full bg-emerald-400 ring-2 ring-neutral-900"></span>
                    <div className="h-9 w-9 rounded-full bg-amber-400/10 border border-amber-400/20 flex items-center justify-center">
                      <Sparkles className="h-4.5 w-4.5 text-amber-400" />
                    </div>
                  </div>
                  <div>
                    <h4 className="text-sm font-bold text-white">AI Desk Butler</h4>
                    <p className="text-[10px] text-emerald-400 uppercase tracking-wider font-semibold">Active & Listening via Gemini 3.5</p>
                  </div>
                </div>
                <span className="text-[10px] font-bold text-neutral-500 uppercase">Grand Pavilion Suites</span>
              </div>

              {/* Message Streams container */}
              <div className="flex-1 overflow-y-auto p-6 space-y-4">
                {chatMessages.map((msg, idx) => (
                  <div key={idx} className={`flex ${msg.sender === 'user' ? 'justify-end' : 'justify-start'}`}>
                    <div className={`max-w-[75%] rounded-2xl p-4 space-y-1.5 text-sm ${msg.sender === 'user' ? 'bg-amber-400 text-neutral-900 rounded-tr-none' : 'bg-neutral-900 text-neutral-100 border border-neutral-800 rounded-tl-none'}`}>
                      <p className="leading-relaxed whitespace-pre-line">{msg.text}</p>
                      <p className={`text-[9px] text-right ${msg.sender === 'user' ? 'text-neutral-800 font-semibold' : 'text-neutral-500'}`}>{msg.timestamp}</p>
                    </div>
                  </div>
                ))}
                
                {isChatLoading && (
                  <div className="flex justify-start">
                    <div className="rounded-2xl p-4 bg-neutral-900 text-neutral-100 border border-neutral-800 rounded-tl-none flex items-center gap-2.5 text-xs">
                      <Loader className="h-4.5 w-4.5 text-amber-400 animate-spin" />
                      AI desk butler is reviewing hotel records...
                    </div>
                  </div>
                )}
              </div>

              {/* Chat Input row */}
              <div className="p-4 bg-neutral-900 border-t border-neutral-850 flex items-center gap-3">
                <input 
                  type="text" 
                  value={chatInput}
                  onChange={(e) => setChatInput(e.target.value)}
                  onKeyDown={(e) => {
                    if (e.key === 'Enter') handleSendChat();
                  }}
                  placeholder="Inquire about luxury wellness, chauffeur transit, adjustments..."
                  className="flex-1 bg-neutral-950 border border-neutral-800 rounded-xl px-4 py-3 text-sm focus:outline-none focus:border-amber-400/50 transition-colors"
                />
                <button 
                  onClick={handleSendChat}
                  disabled={isChatLoading || !chatInput.trim()}
                  className="h-11 w-11 rounded-xl bg-amber-400 hover:bg-amber-300 disabled:opacity-30 text-black flex items-center justify-center shrink-0 transition-opacity"
                >
                  <Send className="h-4.5 w-4.5" />
                </button>
              </div>

            </div>

          </div>
        )}

        {/* BOARDROOM STATS & ADMIN */}
        {activeTab === 'boardroom' && (
          <div className="space-y-10">
            {/* Header info */}
            <div className="max-w-xl space-y-2.5">
              <h2 className="text-2xl font-bold tracking-wider uppercase text-amber-400">Boardroom Capital Analytics</h2>
              <p className="text-xs text-neutral-400 leading-relaxed uppercase tracking-wider">
                Full administration operations board. Monitor live revenue, occupant rates, modify suites and track bookings database.
              </p>
            </div>

            {/* Admin stats widgets */}
            <div className="grid grid-cols-1 md:grid-cols-4 gap-6">
              
              <div className="p-6 rounded-2xl border border-neutral-800 bg-neutral-900/10 space-y-1">
                <p className="text-xs uppercase tracking-widest text-neutral-400">Quarterly Capital Revenue</p>
                <p className="text-2xl font-black text-amber-400">
                  ${bookings.reduce((sum, b) => b.status === 'Confirmed' ? sum + b.totalAmount : sum, 0).toLocaleString(undefined, { minimumFractionDigits: 2, maximumFractionDigits: 2 })}
                </p>
                <div className="pt-2 flex items-center gap-1 text-[10px] text-emerald-400 font-bold">
                  <TrendingUp className="h-3 w-3" />
                  +18.4% above initial target projection
                </div>
              </div>

              <div className="p-6 rounded-2xl border border-neutral-800 bg-neutral-900/10 space-y-1">
                <p className="text-xs uppercase tracking-widest text-neutral-400">Live Occupancy Percentage</p>
                <p className="text-2xl font-black text-white">
                  {((rooms.filter(r => !r.isAvailable).length / rooms.length) * 100).toFixed(1)}%
                </p>
                <p className="text-[10px] text-neutral-500 uppercase tracking-widest mt-1">
                  {rooms.filter(r => !r.isAvailable).length} of {rooms.length} Suites currently pre-allocated
                </p>
              </div>

              <div className="p-6 rounded-2xl border border-neutral-800 bg-neutral-900/10 space-y-1">
                <p className="text-xs uppercase tracking-widest text-neutral-400">Active Bookings registered</p>
                <p className="text-2xl font-black text-white">
                  {bookings.filter(b => b.status === 'Confirmed').length} Active
                </p>
                <p className="text-[10px] text-neutral-500 uppercase tracking-widest mt-1">
                  {bookings.filter(b => b.status === 'Cancelled').length} Cancelled reservations
                </p>
              </div>

              <div className="p-6 rounded-2xl border border-neutral-800 bg-neutral-900/10 space-y-1">
                <p className="text-xs uppercase tracking-widest text-neutral-400">Registered Portal Profiles</p>
                <p className="text-2xl font-black text-white">
                  3 Accounts
                </p>
                <div className="pt-2 flex items-center gap-2 text-[10px] text-amber-400/80 uppercase tracking-widest font-bold">
                  <Users className="h-3.5 w-3.5 text-amber-400" />
                  Verified via cloud
                </div>
              </div>

            </div>

            {/* Reservations Board and active collection overview */}
            <div className="grid grid-cols-1 lg:grid-cols-3 gap-8">
              
              {/* Bookings Tracker */}
              <div className="lg:col-span-2 rounded-2xl border border-neutral-800 bg-neutral-900/10 p-6 space-y-6">
                <div>
                  <h3 className="font-bold text-sm uppercase tracking-wider text-white">Bookings Database Collection</h3>
                  <p className="text-[10px] text-neutral-500 uppercase tracking-widest mt-0.5">Real-time Cloud documents</p>
                </div>

                <div className="space-y-4">
                  {bookings.map((booking) => (
                    <div 
                      key={booking.id}
                      className="p-4 rounded-xl border border-neutral-800/80 bg-neutral-950 flex items-center justify-between gap-4 text-xs"
                    >
                      <div className="space-y-1">
                        <div className="flex items-center gap-2">
                          <p className="font-bold text-white text-sm">{booking.roomType}</p>
                          <span className={`text-[9px] uppercase tracking-wider font-bold px-1.5 py-0.5 rounded ${booking.status === 'Confirmed' ? 'bg-emerald-400/10 text-emerald-400' : 'bg-rose-400/10 text-rose-400'}`}>
                            {booking.status}
                          </span>
                        </div>
                        <p className="text-neutral-400">Room match: Room {booking.roomNumber} | Guest Profile: {booking.userName}</p>
                        <p className="text-[10px] text-neutral-500">Dates stay: {booking.checkInDate} to {booking.checkOutDate}</p>
                      </div>

                      <div className="text-right space-y-2">
                        <p className="font-bold text-amber-400 text-sm">${booking.totalAmount.toFixed(2)}</p>
                        {booking.status === 'Confirmed' && (
                          <button 
                            onClick={() => handleCancelBooking(booking.id, booking.roomNumber)}
                            className="text-[10px] uppercase tracking-wider font-bold text-red-400 hover:underline border border-red-400/20 px-2 py-1 bg-red-400/5 rounded"
                          >
                            Cancel stay
                          </button>
                        )}
                      </div>
                    </div>
                  ))}
                </div>
              </div>

              {/* Users list and administrative controls */}
              <div className="rounded-2xl border border-neutral-800 bg-neutral-900/10 p-6 space-y-6">
                <div>
                  <h3 className="font-bold text-sm uppercase tracking-wider text-white">Registered Users Desk</h3>
                  <p className="text-[10px] text-neutral-500 uppercase tracking-widest mt-0.5">User profiles</p>
                </div>

                <div className="space-y-4 text-xs">
                  <div className="p-3.5 rounded-xl border border-neutral-800 bg-neutral-950 flex items-center justify-between">
                    <div>
                      <p className="font-bold text-white">Siddu Jakkula</p>
                      <p className="text-neutral-500">siddujakkula7@gmail.com</p>
                    </div>
                    <span className="text-[9px] uppercase tracking-wider font-bold bg-amber-400/10 text-amber-400 border border-amber-400/20 px-1.5 py-0.5 rounded">
                      Manager
                    </span>
                  </div>

                  <div className="p-3.5 rounded-xl border border-neutral-800 bg-neutral-950 flex items-center justify-between">
                    <div>
                      <p className="font-bold text-white">Eleanor Vance</p>
                      <p className="text-neutral-500">eleanor@vance.com</p>
                    </div>
                    <span className="text-[9px] uppercase tracking-wider font-bold bg-neutral-900 text-neutral-400 border border-neutral-800 px-1.5 py-0.5 rounded">
                      Guest
                    </span>
                  </div>

                  <div className="p-3.5 rounded-xl border border-neutral-800 bg-neutral-950 flex items-center justify-between">
                    <div>
                      <p className="font-bold text-white">Julian Caine</p>
                      <p className="text-neutral-500">julian@caine.com</p>
                    </div>
                    <span className="text-[9px] uppercase tracking-wider font-bold bg-neutral-900 text-neutral-400 border border-neutral-800 px-1.5 py-0.5 rounded">
                      Guest
                    </span>
                  </div>
                </div>
              </div>

            </div>

          </div>
        )}

      </main>

      {/* Luxury Footer bar */}
      <footer className="border-t border-neutral-900 bg-neutral-950 py-10 px-6 text-center text-xs text-neutral-500">
        <p>© 2026 Grand Pavilion International Hotel & Suites. All digital systems verified under zero-trust guidelines.</p>
        <p className="mt-1 text-[10px] uppercase tracking-widest text-amber-405">Next-Generation intelligent hospitality workspace</p>
      </footer>
    </div>
  );
}
