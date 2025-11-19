# NixOS Flake (Sway/Home Manager) Manuel Kurulum Adımları

Bu rehber, NixOS minimal ISO üzerinden, Flake yapınızı kullanarak Monster laptopunuz için kurulumu tamamlamanızı sağlar.

## I. Kurulum Ortamını Başlatma

### Önyükleme
NixOS Minimal ISO ile başlatın ve root olarak giriş yapın.

### İnternet Kontrolü
Ağ bağlantınızı doğrulayın:
```bash
ping -c 3 google.com
```

### Gerekli Araçları Yükleme
Flake yapısını kullanmak ve indirmek için git yükleyin:
```bash
nix-env -iA nixos.git
```

---

## II. Disk Bölümlendirme (EFI/GPT)

Bu adımlarda disk adınızın `/dev/sda` olduğunu varsayıyorum. **Kendi disk adınızı kontrol edin:**
```bash
lsblk
```

### Diski Bölümlendirme
Diski GPT formatında bölmek için `gdisk` kullanın:
```bash
gdisk /dev/sda
```

**Bölüm Yapısı:**
- **P1 (EFI):** 512M (Type: `EF00`)
- **P2 (SWAP):** 8G (Type: `8200`)
- **P3 (Kök):** Kalan Alan (Type: `8300`)

**gdisk Komutları:**
```
o          # Yeni GPT tablosu oluştur
n          # Yeni bölüm
1          # Bölüm numarası
[Enter]    # İlk sektör (varsayılan)
+512M      # Boyut
EF00       # EFI System türü
n          # Yeni bölüm
2          # Bölüm numarası
[Enter]    # İlk sektör (varsayılan)
+8G        # Boyut
8200       # Linux swap türü
n          # Yeni bölüm
3          # Bölüm numarası
[Enter]    # İlk sektör (varsayılan)
[Enter]    # Son sektör (kalan alan)
8300       # Linux filesystem türü
w          # Değişiklikleri yaz ve çık
y          # Onayla
```

### Dosya Sistemlerini Oluşturma
```bash
mkfs.fat -F 32 /dev/sda1         # EFI Bölümü
mkswap /dev/sda2                  # SWAP Bölümü
mkfs.ext4 -L nixos /dev/sda3     # Kök Bölümü
```

### Swap'ı Etkinleştirme
```bash
swapon /dev/sda2
```

---

## III. Dosya Sistemini Bağlama (Mounting)

### Kök Bölümünü Bağlama
```bash
mount /dev/sda3 /mnt
```

### EFI Bölümünü Bağlama
```bash
mkdir -p /mnt/boot
mount /dev/sda1 /mnt/boot
```

**Doğrulama:**
```bash
mount | grep /mnt
```

---

## IV. Flake Yapısını Diske Kopyalama

Bu adımda, oluşturduğunuz Flake yapısını Git deposundan diskin `/mnt` alanına kopyalayacaksınız.

### Konfigürasyon Dizinine Gitme
```bash
cd /mnt
```

### Flake Yapısını Klonlama
```bash
git clone https://github.com/aethrox/swaynix.git nixos
cd nixos
```

**Alternatif:** Eğer kendi fork'unuzu kullanıyorsanız:
```bash
git clone https://github.com/KULLANICI_ADINIZ/swaynix.git nixos
cd nixos
```

### Donanım Kontrolü (KRİTİK ADIM)

NVIDIA Hibrit grafiklerin doğru çalışması için Bus ID'lerini kontrol edin ve düzenleyin.

#### Bus ID'lerini Görüntüleme
```bash
lspci -k | grep -A 3 -E "(VGA|3D)"
```

**Örnek Çıktı:**
```
00:02.0 VGA compatible controller: Intel Corporation UHD Graphics 630
01:00.0 VGA compatible controller: NVIDIA Corporation TU116M [GeForce GTX 1660 Ti Mobile]
```

Bu durumda:
- Intel: `PCI:0:2:0` (00:02.0 formatından dönüştürülmüş)
- NVIDIA: `PCI:1:0:0` (01:00.0 formatından dönüştürülmüş)

#### Bus ID'lerini Düzenleme
```bash
nano nixos/hardware.nix
```

`hardware.nix` dosyasında şu satırları bulun ve kendi Bus ID'lerinize göre düzenleyin:
```nix
hardware.nvidia.prime = {
  offload.enable = true;
  nvidiaBusId = "PCI:1:0:0";      # Kendi NVIDIA Bus ID'nizi yazın
  intelBusId = "PCI:0:2:0";       # Kendi Intel Bus ID'nizi yazın
};
```

**Bus ID Formatı:**
- `lspci` çıktısı: `01:00.0` → NixOS formatı: `PCI:1:0:0`
- `lspci` çıktısı: `00:02.0` → NixOS formatı: `PCI:0:2:0`

**Not:** Bus ID'leri yanlış olursa sistem düzgün başlamayabilir veya grafik sorunları yaşayabilirsiniz.

### Kullanıcı Adını Düzenleme (Opsiyonel)

Eğer varsayılan "user" kullanıcı adını değiştirmek istiyorsanız:
```bash
nano nixos/users.nix
```

`users.users.user` kısmını kendi kullanıcı adınızla değiştirin:
```nix
users.users.KULLANICI_ADINIZ = {
  isNormalUser = true;
  description = "Kullanıcı Açıklaması";
  extraGroups = [ "wheel" "video" "audio" "networkmanager" ];
  shell = pkgs.zsh;
};
```

Ayrıca `flake.nix` ve `home/home.nix` dosyalarında da kullanıcı adını güncellemeniz gerekebilir.

---

## V. Kurulumu Başlatma

### Donanım Algılama (Opsiyonel)
Temel donanım dosyalarını oluşturun (dosya sistemi Flake tarafından yönetileceği için gerekli değil, ancak bazı donanım ayarları için yararlı olabilir):
```bash
nixos-generate-config --root /mnt --no-filesystems
```

**Not:** `--no-filesystems` bayrağı, dosya sistemi ayarlarını atlar çünkü bunlar Flake yapınızda zaten tanımlı.

### Kurulum Komutu
Klonladığınız Flake dizinini kullanarak kurulumu başlatın:
```bash
nixos-install --flake /mnt/nixos#nixos-laptop
```

**Komut Açıklaması:**
- `/mnt/nixos`: Flake dizininin yolu
- `#nixos-laptop`: `flake.nix` içinde tanımlı konfigürasyon adı

**Kurulum Süreci:**
1. Flake bağımlılıkları indirilecek
2. Sistem yapılandırması derlenecek
3. Sistem `/mnt` dizinine kurulacak

### Kullanıcı Parolası Ayarlama
Kurulum sırasında root parolası sorulacak. Ayrıca, kullanıcı parolasını da ayarlamanız gerekebilir:
```bash
passwd user
```

Eğer kullanıcı adınızı değiştirdiyseniz:
```bash
passwd KULLANICI_ADINIZ
```

---

## VI. Sonlandırma

### Yeniden Başlatma
```bash
reboot
```

### USB'yi Çıkarma
Bilgisayar yeniden başlarken USB belleğinizi çıkarın ve yeni NixOS sisteminize giriş yapın.

### İlk Giriş

Sisteme giriş yaptıktan sonra:

1. **Sway'i Başlatma:**
   ```bash
   sway
   ```

2. **Konfigürasyonu Güncelleme:**
   Gelecekte konfigürasyonu güncellemek için:
   ```bash
   cd ~/nixos  # veya flake dizininizin yolu
   sudo nixos-rebuild switch --flake .#nixos-laptop
   ```

3. **Home Manager Güncelleme:**
   ```bash
   home-manager switch --flake ~/nixos#user
   ```

---

## VII. Sorun Giderme

### Kurulum Sırasında Hata Alırsanız

1. **Flake Hatası:**
   ```bash
   # Flake'leri güncelle
   cd /mnt/nixos
   nix flake update
   ```

2. **NVIDIA Bus ID Hatası:**
   - `lspci` ile Bus ID'leri tekrar kontrol edin
   - `hardware.nix` dosyasını düzenleyin
   - Kurulumu tekrar deneyin

3. **Ağ Bağlantısı Sorunu:**
   ```bash
   # NetworkManager'ı manuel başlat
   systemctl start NetworkManager
   ```

### Sistem Başlamazsa

1. **Grafik Sorunları:**
   - Bus ID'leri kontrol edin
   - `hardware.nix` dosyasını gözden geçirin
   - Alternatif olarak, sadece Intel GPU ile başlatmayı deneyin

2. **Boot Sorunları:**
   - EFI bölümünün doğru bağlandığından emin olun
   - `boot.loader.systemd-boot.enable = true` olduğunu kontrol edin

---

## VIII. Önemli Notlar

### Güvenlik
- Varsayılan konfigürasyonda `security.sudo.wheelNeedsPassword = false` ayarı vardır (şifresiz sudo)
- Çok kullanıcılı sistemler için `nixos/users.nix` dosyasında `true` yapın

### Paket Lisansları
- Google Chrome gibi unfree paketler için `allowUnfree = true` ayarı `flake.nix` içinde zaten yapılmıştır

### Konfigürasyon Yolu
- Kurulum sonrası konfigürasyon dosyalarınız `/etc/nixos/` altında olacaktır
- Veya Flake dizininizi istediğiniz yere kopyalayabilirsiniz

### Sway Başlatma
- Sway otomatik olarak başlamaz (display manager yok)
- Her oturumda `sway` komutu ile başlatmanız gerekir
- Veya `~/.zprofile` veya `~/.bash_profile` dosyasına ekleyebilirsiniz:
  ```bash
  if [ -z "$DISPLAY" ] && [ "$(tty)" = "/dev/tty1" ]; then
    exec sway
  fi
  ```

---

## IX. Ek Kaynaklar

- **Proje Dokümantasyonu:** `PROJECT_SUMMARY.md`
- **NixOS Doğrulama:** `NIXOS_VERIFICATION.md`
- **Sway Doğrulama:** `SWAY_VERIFICATION.md`
- **GitHub Repository:** https://github.com/aethrox/swaynix

---

## X. Hızlı Referans Komutları

```bash
# Disk bölümlerini görüntüle
lsblk

# Bus ID'leri kontrol et
lspci -k | grep -A 3 -E "(VGA|3D)"

# Flake'i klonla
git clone https://github.com/aethrox/swaynix.git nixos

# Kurulumu başlat
nixos-install --flake /mnt/nixos#nixos-laptop

# Konfigürasyonu güncelle
sudo nixos-rebuild switch --flake .#nixos-laptop

# Home Manager'ı güncelle
home-manager switch --flake .#user
```

---

**Başarılar!** 🚀

Bu rehberi takip ederek NixOS Sway konfigürasyonunuzu başarıyla kurabilirsiniz. Sorun yaşarsanız, GitHub repository'deki issue'ları kontrol edin veya yeni bir issue açın.

