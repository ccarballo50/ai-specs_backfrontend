import type { NextConfig } from "next";

const nextConfig: NextConfig = {
  async rewrites() {
    return [
      {
        source: "/api/:path*",
        destination: "http://core_wrapper:8080/:path*",
      },
    ];
  },
};

export default nextConfig;
