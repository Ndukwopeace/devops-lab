import { describe, it, expect } from "vitest";
import { getServiceStatus } from "../utils/service-status";

describe("Service status", () => {
    it("returns Online for a healthy service", () => {
        expect(getServiceStatus(true)).toBe("Online");
    });

    it("returns Offline for an unhealthy service", () => {
        expect(getServiceStatus(false)).toBe("Offline");
    });
});