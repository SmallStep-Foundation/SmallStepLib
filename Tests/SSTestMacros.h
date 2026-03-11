//
//  SSTestMacros.h
//  SmallStepLib — shared test macros for unit tests
//
//  Use from app tests: #import "SSTestMacros.h" (with -I path to SmallStepLib/Tests)
//

#ifndef SSTestMacros_h
#define SSTestMacros_h

static int _ss_tests_run = 0;
static int _ss_tests_failed = 0;

#define SS_TEST_ASSERT(cond, msg) do { \
    _ss_tests_run++; \
    if (!(cond)) { \
        _ss_tests_failed++; \
        NSLog(@"FAIL %s:%d %s — %s", __FILE__, __LINE__, #cond, (msg)); \
    } \
} while (0)

#define SS_TEST_ASSERT_EQUAL_STR(a, b, msg) do { \
    _ss_tests_run++; \
    NSString *_a = (a); \
    NSString *_b = (b); \
    BOOL _eq = (_a == _b) || (_a && _b && [_a isEqualToString: _b]); \
    if (!_eq) { \
        _ss_tests_failed++; \
        NSLog(@"FAIL %s:%d expected \"%@\" got \"%@\" — %s", __FILE__, __LINE__, _b, _a, (msg)); \
    } \
} while (0)

#define SS_TEST_SUMMARY() do { \
    NSLog(@"Tests: %d run, %d failed", _ss_tests_run, _ss_tests_failed); \
} while (0)

#define SS_TEST_RETURN() (_ss_tests_failed ? 1 : 0)

#endif /* SSTestMacros_h */
