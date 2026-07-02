import api from "./api";
import { Name } from "@/types/name";

export interface CreateNameRequest {
    name: string;
}

export interface UpdateNameRequest {
    name: string;
}

export async function getNames(): Promise<Name[]> {
    const response = await api.get<Name[]>("/names");
    console.log(response.data);
    return response.data;
}

export async function getName(id: number): Promise<Name> {
    const response = await api.get<Name>(`/names/${id}`);
    return response.data;
}

export async function createName(
    request: CreateNameRequest
): Promise<Name> {
    const response = await api.post<Name>("/names", request);
    return response.data;
}

export async function updateName(
    id: number,
    request: UpdateNameRequest
): Promise<Name> {
    const response = await api.put<Name>(`/names/${id}`, request);
    return response.data;
}

export async function deleteName(id: number): Promise<void> {
    await api.delete(`/names/${id}`);
}