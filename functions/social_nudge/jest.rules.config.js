// Security-rules tests. They need the Firebase emulators, so they run via
// `npm run test:rules` (emulators:exec) and not in the default `npm test`.
module.exports = {
  preset: 'ts-jest',
  testEnvironment: 'node',
  roots: ['<rootDir>/test/rules'],
  testMatch: ['**/*.rules.test.ts'],
  testTimeout: 30000,
};
