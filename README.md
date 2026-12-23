<div align="center">
  <img src="assets/icon.png" alt="VidroCalc Pro Icon" width="112" height="112" />

  <h1>VidroCalc Pro</h1>
  <p><strong>Calculadora estilo iPhone para Android com tema Vidro Líquido, personalização total e código 100% aberto.</strong></p>

  <p>
    <a href="https://github.com/manthonyalexandre-art/vidrocalc-pro/releases/latest">
      <img src="https://img.shields.io/badge/Download-APK%20v1.0.0-FF9F0A?style=for-the-badge&logo=android&logoColor=white" alt="Download APK" />
    </a>
    <a href="https://www.virustotal.com/gui/file/ce02750ac7fb68ed3f14b160990a94746e37f4fd6312c52162aa7c37842572db">
      <img src="https://img.shields.io/badge/VirusTotal-Verificar%20SHA--256-394EFF?style=for-the-badge&logo=virustotal&logoColor=white" alt="Verificar no VirusTotal" />
    </a>
    <a href="LICENSE">
      <img src="https://img.shields.io/badge/Licença-MIT-10B981?style=for-the-badge" alt="Licença MIT" />
    </a>
    <img src="https://img.shields.io/badge/Android-7.0%20--%2016-0A84FF?style=for-the-badge&logo=android&logoColor=white" alt="Android 7.0+" />
  </p>

  <p>
    <a href="#-download">Download</a> ·
    <a href="#-segurança-e-verificação-virustotal">Segurança & VirusTotal</a> ·
    <a href="#-recursos">Recursos</a> ·
    <a href="#-como-compilar-você-mesmo">Compilar do Zero</a>
  </p>
</div>

---

## 📥 Download

Baixe o instalador oficial diretamente na aba **[Releases](https://github.com/manthonyalexandre-art/vidrocalc-pro/releases/latest)**:

| Arquivo | Versão | Tamanho | Arquiteturas | Android Mínimo |
| :--- | :---: | :---: | :---: | :---: |
| **`VidroCalcPro.apk`** | `1.0.0` | `49,1 MB` | `arm64-v8a`, `armeabi-v7a`, `x86_64` | Android 7.0 (API 24) |
| **`CHECKSUMS.txt`** | `1.0.0` | `< 1 KB` | Hashes oficiais (`SHA-256`, `SHA-1`, `MD5`) | — |

> 💡 **Preview interativa no navegador:** abra o arquivo [`preview/index.html`](preview/index.html) para testar os temas e funções sem precisar instalar.

---

## 🛡️ Segurança e Verificação (VirusTotal)

O **VidroCalc Pro** foi construído com transparência total para que qualquer pessoa possa auditar o código, conferir as permissões e validar o APK antes de instalar.

### 1. Zero permissões sensíveis (100% offline)
Saída real de `aapt dump permissions VidroCalcPro.apk`:
```text
package: com.vidrocalc.vidro_calc
permission: com.vidrocalc.vidro_calc.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION
uses-permission: name='com.vidrocalc.vidro_calc.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION'
```
- **Sem permissão de Internet** — nenhum dado sai do seu celular.
- **Sem acesso** a câmera, microfone, contatos, SMS, localização ou armazenamento.
- Sem rastreadores, sem anúncios, sem SDKs de terceiros (usa apenas o SDK oficial do Flutter + `SharedPreferences` nativo do Android).

### 2. Verificar no VirusTotal
Você pode auditar o APK diretamente no VirusTotal pelo hash abaixo ou enviando o arquivo baixado em **[virustotal.com](https://www.virustotal.com/)**:

- **Página do hash no VirusTotal:**
  `https://www.virustotal.com/gui/file/ce02750ac7fb68ed3f14b160990a94746e37f4fd6312c52162aa7c37842572db`
- **Observação transparente:** o hash fica disponível imediatamente para consulta e envio independente; se você for a primeira pessoa a enviar o arquivo ao VirusTotal, basta fazer o upload do `VidroCalcPro.apk` na página inicial para gerar o relatório público completo dos antivírus.

### 3. Checksums oficiais (`VidroCalcPro.apk` v1.0.0)
| Algoritmo | Hash |
| :--- | :--- |
| **SHA-256** | `ce02750ac7fb68ed3f14b160990a94746e37f4fd6312c52162aa7c37842572db` |
| **SHA-1** | `1064bbf2be4a5420d5ba06999a4427f3d5b7c01d` |
| **MD5** | `3c2d95e699c995a29d89cf6d2baf9fc4` |

**Como conferir o hash no seu computador:**
- **Linux / macOS:**
  ```bash
  sha256sum VidroCalcPro.apk
  ```
- **Windows (PowerShell ou CMD):**
  ```powershell
  certutil -hashfile VidroCalcPro.apk SHA256
  ```

### 4. Sobre o aviso do Android ao instalar APKs externos
Por ser distribuído fora da Google Play Store e assinado com a chave de depuração padrão do Android (`CN=Android Debug`), o Android / Play Protect pode exibir um alerta genérico de *"app de fonte desconhecida"*. Isso é normal para qualquer APK aberto distribuído no GitHub. Se preferir, você também pode auditar [`SECURITY.md`](SECURITY.md) ou **compilar o seu próprio APK** a partir deste repositório.

---

## ✨ Recursos

- **8 Temas Profissionais**
  - **Vidro Líquido** *(Recomendado)* — glassmorphism real com `BackdropFilter` sobre esferas luminosas animadas
  - **Vidro Gelo** *(Recomendado)* — cristal claro perolado
  - **iOS Escuro** (OLED clássico `#000000`) & **iOS Claro**
  - **Titânio Pro**, **Esmeralda**, **Âmbar Dusk** e **Safira**
- **Estúdio de Personalização**
  - Controle de **intensidade do vidro** (fosco & brilho)
  - **7 cores de destaque** (Laranja iOS, Azul Safira, Esmeralda, Coral, Ciano Gelo, Ouro, Titânio)
  - **3 formatos de botão** (Círculo iOS, Squircle, Pílula)
  - Fundo animado, prévia em tempo real, vibração tátil e som de clique
  - Formatação **Brasil (`1.234,56`)** ou **Internacional (`1,234.56`)** e seleção de casas decimais
- **Calculadora Estilo iPhone + Científica (`fx`)**
  - Porcentagem inteligente (`200 + 10% = 220`), arrastar no visor para apagar, tocar para copiar, segurar para colar
  - Modo científico completo: `2ⁿᵈ`, `DEG/RAD`, `sin/cos/tan`, inversas, hiperbólicas, `ln`, `log₁₀`, `x²`, `x³`, `xʸ`, `eˣ`, `10ˣ`, `√x`, `∛x`, `1/x`, `x!`, `π`, `e`, `EE`, `Rand`
  - Memória completa: `MC`, `M+`, `M−`, `MR`
- **Ferramentas Integradas**
  - **Histórico** salvo offline com busca, favoritos, copiar e reutilizar expressão/resultado
  - **Conversor** com 9 categorias: Moeda *(cotações de referência offline)*, Distância, Peso, Temperatura, Área, Volume, Velocidade, Dados e Tempo
  - **Desconto & Gorjeta** com divisão de conta por pessoas

---

## 🛠️ Como compilar você mesmo

O repositório também conta com workflow de CI no **[GitHub Actions](.github/workflows/build-apk.yml)** que executa `flutter analyze`, `flutter test`, gera o APK e calcula o `SHA-256` automaticamente.

Para compilar localmente (Flutter 3.x + Android SDK):
```bash
git clone https://github.com/manthonyalexandre-art/vidrocalc-pro.git
cd vidrocalc-pro
flutter pub get
flutter analyze
flutter test
flutter build apk --release
```
O APK gerado ficará em `build/app/outputs/flutter-apk/app-release.apk`.

---

## 📂 Estrutura do Projeto

```text
lib/
├── main.dart                     # Entrada do app e tema edge-to-edge
├── theme/calc_theme.dart         # 8 temas, cores de destaque e configurações
├── engine/
│   ├── calc_engine.dart          # Parser seguro, científica e formatação BR/US
│   └── unit_converter.dart       # 9 categorias de conversão offline
├── services/storage_service.dart # Persistência nativa (SharedPreferences)
├── screens/calculator_screen.dart
└── widgets/                      # GlassSurface, botões, histórico, temas e conversor
```

---

## 📄 Licença

Distribuído sob a licença **[MIT](LICENSE)**. Consulte [`SECURITY.md`](SECURITY.md) para detalhes de auditoria e política de segurança.
