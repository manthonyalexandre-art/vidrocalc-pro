# Política de Segurança — VidroCalc Pro

A transparência e a segurança dos usuários são prioridade no **VidroCalc Pro**.

## Resumo de Privacidade e Permissões

O aplicativo funciona **100% offline** e não solicita permissões sensíveis do Android. As únicas entradas declaradas no manifesto do APK `v1.0.0` são:

```text
package: com.vidrocalc.vidro_calc
permission: com.vidrocalc.vidro_calc.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION
uses-permission: name='com.vidrocalc.vidro_calc.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION'
```

- ❌ Sem acesso à **Internet**
- ❌ Sem acesso a **câmera, microfone, contatos, SMS ou localização**
- ❌ Sem **anúncios**, **analytics** ou **rastreamento**
- ✅ Apenas persistência local via `SharedPreferences` nativo (para salvar tema, preferências e histórico no próprio aparelho)

## Verificação do APK Oficial

Sempre confira o hash do APK antes de instalar, especialmente se baixado fora da página oficial de Releases:

- **Arquivo:** `VidroCalcPro.apk` (`v1.0.0`, `49091529` bytes)
- **SHA-256:** `ce02750ac7fb68ed3f14b160990a94746e37f4fd6312c52162aa7c37842572db`
- **SHA-1:** `1064bbf2be4a5420d5ba06999a4427f3d5b7c01d`
- **MD5:** `3c2d95e699c995a29d89cf6d2baf9fc4`

### Escaneamento no VirusTotal
Consulte ou envie o arquivo em:
- https://www.virustotal.com/gui/file/ce02750ac7fb68ed3f14b160990a94746e37f4fd6312c52162aa7c37842572db

## Assinatura Digital

O APK da release `v1.0.0` está assinado com a chave de depuração padrão do SDK Android (`CN=Android Debug`), o que permite instalação direta para testes e uso pessoal:

- **Certificado SHA-256:** `08848713df09a47a5bfcaa372e1d4bef0ddccaddaa706c1bd8b10a434f2ea9f7`

Para distribuição em lojas oficiais (como Google Play), recomenda-se recompilar o código-fonte e assinar com uma keystore privada própria.

## Como Reportar Vulnerabilidades

Se você identificar qualquer problema de segurança ou bug crítico, abra uma **Issue** neste repositório descrevendo os passos para reproduzir o problema. Não publique credenciais ou dados pessoais em issues públicas.
