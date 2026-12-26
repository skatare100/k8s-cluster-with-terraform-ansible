import http from "k6/http";
import { check, sleep } from "k6";

export const options = {
  vus: 5,
  duration: "30s",
  thresholds: {
    http_req_failed: ["rate<0.01"],
    http_req_duration: ["p(95)<500"],
  },
};

export default function () {
  const baseUrl = __ENV.BASE_URL || "http://localhost:8000";
  const response = http.get(baseUrl + "/healthz");
  check(response, {
    "health endpoint returns 200": (r) => r.status === 200,
  });
  sleep(1);
}
