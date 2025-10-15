#include <efi.h>
#include <efilib.h>

EFI_STATUS EFIAPI efi_main (EFI_HANDLE ImageHandle, EFI_SYSTEM_TABLE *SystemTable) {
    InitializeLib(ImageHandle, SystemTable);

    Print(L"Hello from UEFI!\n");
    Print(L"Your firmware booted this .EFI binary successfully.\n");

	EFI_INPUT_KEY Key;
	SystemTable->ConIn->Reset(SystemTable->ConIn, FALSE);
	SystemTable->ConIn->ReadKeyStroke(SystemTable->ConIn, &Key);

    return EFI_SUCCESS;
}
