import http from 'k6/http';
import { check, sleep } from 'k6';

const users = Number(__ENV.VUS || 4);
const iterations = Number(__ENV.ITERATIONS || 1000000);

if (!Number.isInteger(users) || users < 1 || users > 12) {
  throw new Error('VUS doit être un entier de 1 à 12.');
}
if (!Number.isInteger(iterations) || iterations < 1 || iterations > 5000000) {
  throw new Error('ITERATIONS doit être un entier de 1 à 5000000.');
}

export const options = {
  vus: users,
  duration: '180s',
  noConnectionReuse: true,
  summaryTrendStats: ['avg', 'med', 'p(95)', 'max'],
  thresholds: {
    checks: ['rate>=0.99'],
    http_req_failed: ['rate<0.01'],
  },
};

export default function () {
  const response = http.get('http://ui:8081/utility/stress/' + iterations, {
    timeout: '10s',
  });
  check(response, { 'HTTP 200': (res) => res.status === 200 });
  sleep(0.1);
}
