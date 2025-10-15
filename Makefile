boot:
	mkdir -p build/image/EFI/BOOT
	gcc source/boot.c -c -fno-stack-protector -fpic -fshort-wchar -mno-red-zone -DEFI_FUNCTION_WRAPPER -I/usr/include/efi -I/usr/include/efi/x86_64 -o build/boot.o
	ld build/boot.o /usr/lib/crt0-efi-x86_64.o -nostdlib -znocombreloc -T /usr/lib/elf_x86_64_efi.lds -shared -Bsymbolic -L/usr/lib -l:libgnuefi.a -l:libefi.a -o build/boot.so
	objcopy -j .text -j .sdata -j .data -j .dynamic -j .dynsym -j .rel -j .rela -j .reloc --target=efi-app-x86_64 build/boot.so build/image/EFI/BOOT/BOOTX64.EFI
	dd if=/dev/zero of=build/uefi.img bs=512 count=93750
	parted build/uefi.img -s -a minimal mklabel gpt
	parted build/uefi.img -s -a minimal mkpart EFI FAT16 2048s 93716s
	parted build/uefi.img -s -a minimal toggle 1 boot
	dd if=/dev/zero of=build/part.img bs=512 count=91669
	mformat -i build/part.img -h 32 -t 32 -n 64 -c 1
	mcopy -i build/part.img -s build/image/* ::
	dd if=build/part.img of=build/uefi.img bs=512 count=91669 seek=2048 conv=notrunc
	qemu-system-x86_64 -cpu qemu64 -drive if=pflash,format=raw,readonly=yes,file=source/uefi/OVMF_CODE_4M.fd -drive file=build/uefi.img,if=ide,format=raw -net none

clean:
	rm -rf build/
