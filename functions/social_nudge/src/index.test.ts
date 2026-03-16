import * as fc from 'fast-check';

/**
 * Property-Based Tests for Local Sharing Notification Fix
 * 
 * This file contains preservation tests that verify existing behavior
 * remains unchanged after implementing the bugfix.
 */

// Create mock instances that can be controlled in tests
const mockSendEachForMulticast = jest.fn();
const mockGetUser = jest.fn();
const mockDatabaseRef = jest.fn();
const mockFirestoreCollection = jest.fn();

// Mock Firebase Admin SDK
jest.mock('firebase-admin', () => ({
  initializeApp: jest.fn(),
  messaging: jest.fn(() => ({
    sendEachForMulticast: mockSendEachForMulticast,
  })),
  auth: jest.fn(() => ({
    getUser: mockGetUser,
  })),
  database: jest.fn(() => ({
    ref: mockDatabaseRef,
  })),
  firestore: jest.fn(() => ({
    collection: mockFirestoreCollection,
  })),
}));

jest.mock('firebase-functions/v1', () => ({
  https: {
    onCall: (handler: any) => ({ handler }),
    HttpsError: class HttpsError extends Error {
      constructor(public code: string, message: string) {
        super(message);
        this.name = 'HttpsError';
      }
    },
  },
  logger: {
    info: jest.fn(),
    warn: jest.fn(),
    error: jest.fn(),
  },
}));

// Import after mocks are set up
const indexModule = require('./index');
const SocialNudgeWrapper = indexModule.SocialNudge;
const SocialNudge = SocialNudgeWrapper.handler;

describe('Task 2.1: Broadcast Mode Preservation', () => {
  beforeEach(() => {
    jest.clearAllMocks();
    
    // Setup default mock implementations
    mockGetUser.mockResolvedValue({
      uid: 'sender-123',
      displayName: 'Test Sender',
      email: 'sender@test.com',
    });
    
    mockSendEachForMulticast.mockResolvedValue({
      successCount: 0,
      failureCount: 0,
      responses: [],
    });
  });

  /**
   * **Validates: Requirements 3.1**
   * 
   * Property 3: Preservation - Broadcast Mode
   * 
   * For any local sharing request where NO specific target device is selected
   * (targetDeviceId is null or empty), the SocialNudge function SHALL send
   * notifications to all devices exactly as the original function does.
   * 
   * This test runs on UNFIXED code and should PASS, confirming the baseline
   * broadcast behavior that must be preserved after the fix.
   */
  test('Property: When no targetDeviceId is provided, all device FCM tokens are included in multicast', async () => {
    await fc.assert(
      fc.asyncProperty(
        // Generate random device configurations (1-10 devices)
        fc.array(
          fc.record({
            deviceId: fc.string({ minLength: 5, maxLength: 20 }),
            fcmToken: fc.string({ minLength: 20, maxLength: 50 }),
          }),
          { minLength: 1, maxLength: 10 }
        ),
        async (devices) => {
          // Setup: Create mock device data structure
          const devicesData: Record<string, any> = {};
          const expectedTokens: string[] = [];
          
          for (const device of devices) {
            devicesData[device.deviceId] = {
              private: {
                fcmToken: device.fcmToken,
              },
            };
            expectedTokens.push(device.fcmToken);
          }
          
          // Mock database responses
          const mockDevicesRef = {
            once: jest.fn().mockResolvedValue({
              exists: () => true,
              val: () => devicesData,
            }),
          };
          
          const mockFriendRef = {
            get: jest.fn().mockResolvedValue({
              exists: true,
            }),
          };
          
          const mockUsersCollection = {
            doc: jest.fn().mockReturnValue({
              collection: jest.fn().mockReturnValue({
                doc: jest.fn().mockReturnValue(mockFriendRef),
              }),
            }),
          };
          
          mockDatabaseRef.mockImplementation((path: string) => {
            if (path.includes('/devices')) {
              return mockDevicesRef;
            }
            return {
              once: jest.fn().mockResolvedValue({
                exists: () => false,
                val: () => null,
              }),
            };
          });
          
          mockFirestoreCollection.mockReturnValue(mockUsersCollection);
          
          // Reset the mock to capture this specific call
          mockSendEachForMulticast.mockClear();
          mockSendEachForMulticast.mockResolvedValue({
            successCount: expectedTokens.length,
            failureCount: 0,
            responses: expectedTokens.map(() => ({ success: true })),
          });
          
          // Execute: Call SocialNudge WITHOUT targetDeviceId (broadcast mode)
          const request = {
            senderId: 'test-user-123',
            recipientUid: 'test-user-123',
            filename: 'test-file.pdf',
            // NOTE: No targetDeviceId provided - this is broadcast mode
          };
          
          const context = {
            auth: {
              uid: 'test-user-123',
              token: {},
            },
          };
          
          await SocialNudge(request, context as any);
          
          // Assert: All device FCM tokens should be included in the multicast
          expect(mockSendEachForMulticast).toHaveBeenCalledTimes(1);
          
          const multicastCall = mockSendEachForMulticast.mock.calls[0][0];
          expect(multicastCall.tokens).toBeDefined();
          expect(multicastCall.tokens.length).toBe(expectedTokens.length);
          
          // Verify all tokens are included
          for (const token of expectedTokens) {
            expect(multicastCall.tokens).toContain(token);
          }
          
          // Verify notification structure
          expect(multicastCall.data).toEqual({
            type: 'transfer_request',
            senderId: 'test-user-123',
            recipientUid: 'test-user-123',
            filename: 'test-file.pdf',
          });
          
          expect(multicastCall.notification).toBeDefined();
          expect(multicastCall.notification.title).toBe('Incoming File Request');
        }
      ),
      { numRuns: 20 } // Run 20 random test cases
    );
  });

  /**
   * Additional test: Verify broadcast mode with specific example
   * 
   * This is a concrete example test to complement the property-based test above.
   */
  test('Example: User with 3 devices receives notification on all devices when no targetDeviceId', async () => {
    // Setup: User has 3 devices
    const devicesData = {
      'phone-a': {
        private: {
          fcmToken: 'token-phone-a',
        },
      },
      'phone-b': {
        private: {
          fcmToken: 'token-phone-b',
        },
      },
      'tablet-c': {
        private: {
          fcmToken: 'token-tablet-c',
        },
      },
    };
    
    const mockDevicesRef = {
      once: jest.fn().mockResolvedValue({
        exists: () => true,
        val: () => devicesData,
      }),
    };
    
    mockDatabaseRef.mockImplementation((path: string) => {
      if (path.includes('/devices')) {
        return mockDevicesRef;
      }
      return {
        once: jest.fn().mockResolvedValue({
          exists: () => false,
          val: () => null,
        }),
      };
    });
    
    mockSendEachForMulticast.mockResolvedValue({
      successCount: 3,
      failureCount: 0,
      responses: [
        { success: true },
        { success: true },
        { success: true },
      ],
    });
    
    // Execute: Share file without specifying target device
    const request = {
      senderId: 'user-123',
      recipientUid: 'user-123',
      filename: 'vacation-photo.jpg',
    };
    
    const context = {
      auth: {
        uid: 'user-123',
        token: {},
      },
    };
    
    const result = await SocialNudge(request, context as any);
    
    // Assert: All 3 devices should receive the notification
    expect(result.success).toBe(true);
    expect(result.sent).toBe(3);
    
    const multicastCall = mockSendEachForMulticast.mock.calls[0][0];
    expect(multicastCall.tokens).toEqual([
      'token-phone-a',
      'token-phone-b',
      'token-tablet-c',
    ]);
  });
});
