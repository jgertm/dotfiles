#pragma once

/* USB identity of the K3 Version 2 (QMK), model K3-A3, so hosts and
 * Keychron Launcher see the same device as with the stock firmware. */
#undef PRODUCT_ID
#define PRODUCT_ID 0x1133
#undef DEVICE_VER
#define DEVICE_VER 0x0100
#undef PRODUCT
#define PRODUCT "Keychron K3 "
#define SERIAL_NUMBER_USE_HARDWARE_ID FALSE

#define LED_MATRIX_DEFAULT_ON false

/* Bare arrow presses within this many milliseconds of a text key are dropped. */
#define TYPING_GUARD_TERM 400
