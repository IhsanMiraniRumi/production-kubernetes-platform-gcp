"use client";

import { useState } from "react";

import HealthCard from "@/components/HealthCard";
import NameForm from "@/components/NameForm";
import NameTable from "@/components/NameTable";

export default function Home() {
    const [refreshKey, setRefreshKey] = useState(0);

    return (
        <main className="container">

            <h1>Frontend</h1>

            <HealthCard />

            <NameForm
                refresh={() => setRefreshKey((v) => v + 1)}
            />

            <NameTable refreshKey={refreshKey} />

        </main>
    );
}