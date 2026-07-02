"use client";

import { useEffect, useState } from "react";
import { healthCheck } from "@/services/health";

export default function HealthCard() {
    const [status, setStatus] = useState("Checking...");
    const [healthy, setHealthy] = useState(false);

    useEffect(() => {
        async function check() {
            try {
                await healthCheck();
                setStatus("Backend is Healthy");
                setHealthy(true);
            } catch {
                setStatus("Backend is Unreachable");
                setHealthy(false);
            }
        }

        check();
    }, []);

    return (
        <div
            style={{
                border: "1px solid #ddd",
                borderRadius: 8,
                padding: 20,
                marginBottom: 20,
            }}
        >
            <h2>Health Check</h2>

            <p
                style={{
                    color: healthy ? "green" : "red",
                    fontWeight: "bold",
                }}
            >
                {status}
            </p>
        </div>
    );
}