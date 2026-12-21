import type { Metadata, Viewport } from "next";
import "./globals.css";
export const metadata: Metadata = {
  title: "فنی‌کار شهرکرد | فن‌آوران",
  description: "سامانه معرفی و جست‌وجوی متخصصان فنی شهرکرد؛ ارتباط مستقیم با تعمیرکاران و خدمات معتبر.",
  applicationName: "فنی‌کار شهرکرد",
  manifest: "/manifest.webmanifest"
};
export const viewport: Viewport = { themeColor: "#0b1f3a", width: "device-width", initialScale: 1 };
export default function RootLayout({ children }: Readonly<{ children: React.ReactNode }>) {
  return <html lang="fa" dir="rtl"><body>{children}</body></html>;
}