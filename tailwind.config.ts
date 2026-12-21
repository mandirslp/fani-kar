import type { Config } from "tailwindcss";
const config: Config = {
  content: ["./src/**/*.{js,ts,jsx,tsx,mdx}"],
  theme: { extend: {
    colors: { navy: { 950: "#07152d", 900: "#0b1f3a", 800: "#12345a" }, brand: { 500: "#1687e8", 600: "#0873cf" } },
    boxShadow: { soft: "0 12px 35px rgba(11,31,58,.08)" }
  }},
  plugins: []
};
export default config;