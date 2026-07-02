"use client";

import { useEffect, useState } from "react";
import {
    deleteName,
    getNames,
    updateName,
} from "@/services/name";

import { Name } from "@/types/name";

interface Props {
    refreshKey: number;
}

export default function NameTable({ refreshKey }: Props) {
    const [names, setNames] = useState<Name[]>([]);

    async function load() {
        const data = await getNames();
        setNames(data);
    }

    useEffect(() => {
        load();
    }, [refreshKey]);

    async function edit(item: Name) {
        const value = prompt("Update name", item.name);

        if (!value) return;

        await updateName(item.id, {
            name: value,
        });

        load();
    }

    async function remove(id: number) {
        if (!confirm("Delete this name?")) return;

        await deleteName(id);

        load();
    }

    return (
        <table
            style={{
                width: "100%",
                marginTop: 30,
                borderCollapse: "collapse",
            }}
        >
            <thead>
                <tr>
                    <th>ID</th>
                    <th>Name</th>
                    <th>Created</th>
                    <th>Updated</th>
                    <th>Action</th>
                </tr>
            </thead>

            <tbody>
                {names.map((item) => (
                    <tr key={item.id}>
                        <td>{item.id}</td>

                        <td>{item.name}</td>

                        <td>
                            {new Date(item.created_at).toLocaleString()}
                        </td>

                        <td>
                            {new Date(item.updated_at).toLocaleString()}
                        </td>

                        <td>
                            <button
                                onClick={() => edit(item)}
                                style={{
                                    marginRight: 10,
                                }}
                            >
                                Edit
                            </button>

                            <button
                                onClick={() => remove(item.id)}
                            >
                                Delete
                            </button>
                        </td>
                    </tr>
                ))}
            </tbody>
        </table>
    );
}