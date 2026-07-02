"use client";

import { useState } from "react";
import { createName } from "@/services/name";

interface Props {
    refresh: () => void;
}

export default function NameForm({ refresh }: Props) {
    const [name, setName] = useState("");

    async function submit(e: React.FormEvent) {
        e.preventDefault();

        if (!name.trim()) return;

        await createName({
            name,
        });

        setName("");
        refresh();
    }

    return (
        <form onSubmit={submit}>
            <input
                value={name}
                onChange={(e) => setName(e.target.value)}
                placeholder="Enter Name"
                style={{
                    padding: 10,
                    width: 300,
                }}
            />

            <button
                type="submit"
                style={{
                    marginLeft: 10,
                    padding: "10px 20px",
                }}
            >
                Add
            </button>
        </form>
    );
}