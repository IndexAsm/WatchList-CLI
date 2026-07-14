#include <stdint.h>

/* Provide basic 32-bit multiply/divide/mod helpers for targets without
 * a matching libgcc. These are intentionally simple and rely on C
 * semantics; they're marked externally visible to ensure the linker
 * can find them.
 */

__attribute__((used, externally_visible, noinline)) unsigned int __mulsi3(unsigned int a, unsigned int b)
{
    return a * b;
}

__attribute__((used, externally_visible, noinline)) unsigned int __udivsi3(unsigned int a, unsigned int b)
{
    return a / b;
}

__attribute__((used, externally_visible, noinline)) unsigned int __umodsi3(unsigned int a, unsigned int b)
{
    return a % b;
}
