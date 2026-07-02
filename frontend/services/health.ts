import api from "./api";

export interface HealthResponse {
    status: string;
}

export async function healthCheck(): Promise<HealthResponse> {
    const response = await api.get<HealthResponse>("/health");
    console.log(response)
    return response.data;
} 