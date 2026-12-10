# Diagram Akar — TeamSync (Agile + DB)

Buka file ini di VS Code lalu tekan **Ctrl+Shift+V** (perlu ekstensi *Markdown Preview Mermaid Support*).
Edit sumbernya di `diagram_akar.mmd` (salin perubahan ke blok di bawah), atau langsung di blok ini.

**Warna:** hijau tua = akar · hijau muda = folder · abu = core · kuning = data/database ·
biru = ViewModel · hijau = View · merah muda = fitur Agile (Product Backlog).

```mermaid
%% =====================================================================
%% Diagram Akar (root tree) proyek TeamSync — Agile + Database SQLite
%% Edit di VS Code: pasang ekstensi "Markdown Preview Mermaid Support"
%% atau "Mermaid Preview", lalu buka diagram_akar.md → Ctrl+Shift+V.
%% Export ulang gambar:  npx -p @mermaid-js/mermaid-cli mmdc -i diagram_akar.mmd -o diagram_akar.png -s 2
%% =====================================================================
flowchart LR
    ROOT(["📱 teamsync/<br/>v1.1.0 · Flutter + SQLite"])

    %% ---------------- Akar proyek
    ROOT --> PUB["pubspec.yaml<br/><i>sqflite · path · crypto</i>"]
    ROOT --> ANA["analysis_options.yaml"]
    ROOT --> RDM["README.md"]
    ROOT --> AST[/"assets/data/"/]
    ROOT --> DOC[/"docs/"/]
    ROOT --> TST[/"test/"/]
    ROOT --> LIB[/"lib/"/]

    %% ---------------- assets, docs, test
    AST --> A1["product_backlog.json<br/><i>12 story · 36 item · 5 sprint</i>"]
    DOC --> E1["DATABASE.md"]
    DOC --> E2["PRODUCT_BACKLOG.md"]
    DOC --> E3[/"diagram/"/]
    E3 --> E4["diagram_akar.mmd"]
    TST --> T1["widget_test.dart<br/><i>tagging + backlog</i>"]

    %% ---------------- lib/
    LIB --> CORE[/"core/"/]
    LIB --> DATA[/"data/"/]
    LIB --> VM[/"viewmodels/ (MVVM)"/]
    LIB --> VIEWS[/"views/"/]
    LIB --> WID[/"widgets/"/]
    LIB --> MAIN["main.dart<br/><i>entry, portrait</i>"]
    LIB --> APP["app.dart<br/><i>AppDependencies: DB → Repo → VM</i>"]

    CORE --> C1["app_scope.dart"]
    CORE --> C2["routes.dart"]
    CORE --> C3["theme.dart"]
    CORE --> C4["formatters.dart"]
    CORE --> C5["security.dart<br/><i>hash SHA-256</i>"]

    DATA --> D1["models.dart<br/><i>entitas + Backlog</i>"]
    DATA --> D2["dummy_repository.dart<br/><i>seed data</i>"]
    DATA --> DB[/"database/"/]
    DATA --> RP[/"repositories/"/]
    DB --> DB1[("app_database.dart<br/>SQLite v2 · 10 tabel")]
    RP --> RP1["teamsync_repository.dart"]

    VM --> V1["auth_viewmodel"]
    VM --> V2["report_viewmodel"]
    VM --> V3["report_form_viewmodel"]
    VM --> V4["kendala_viewmodel"]
    VM --> V5["notification_viewmodel"]
    VM --> V6["org_viewmodel"]
    VM --> V7["shell_viewmodel"]
    VM --> V8["backlog_viewmodel<br/><i>Agile</i>"]

    VIEWS --> W1["login/"]
    VIEWS --> W2["shell/ · bottom nav"]
    VIEWS --> W3["dashboard/"]
    VIEWS --> W4["report/<br/><i>list · form · detail</i>"]
    VIEWS --> W5["kendala/"]
    VIEWS --> W6["notifikasi/"]
    VIEWS --> W7["struktur/"]
    VIEWS --> W8["lainnya/"]
    VIEWS --> W9["backlog/<br/><i>Product Backlog</i>"]
    VIEWS --> W10["coming_soon/"]

    WID --> X1["common.dart<br/><i>SoonText · MenuTile · Badge</i>"]
    WID --> X2["report_card.dart"]

    %% ---------------- Gaya per lapisan
    classDef root   fill:#0F766E,stroke:#0B4F4A,color:#fff,font-weight:bold
    classDef folder fill:#E6F2F1,stroke:#0F766E,color:#0B4F4A,font-weight:bold
    classDef core   fill:#F1F5F9,stroke:#64748B,color:#1E293B
    classDef data   fill:#FEF3C7,stroke:#B45309,color:#78350F
    classDef vm     fill:#DBEAFE,stroke:#1D4ED8,color:#1E3A8A
    classDef view   fill:#DCFCE7,stroke:#15803D,color:#14532D
    classDef agile  fill:#FCE7F3,stroke:#BE185D,color:#831843,font-weight:bold
    classDef misc   fill:#FFFFFF,stroke:#CBD5E1,color:#334155

    class ROOT root
    class LIB,AST,DOC,TST,CORE,DATA,VM,VIEWS,WID,DB,RP,E3 folder
    class MAIN,APP,C1,C2,C3,C4,C5,X1,X2 core
    class D1,D2,DB1,RP1 data
    class V1,V2,V3,V4,V5,V6,V7 vm
    class W1,W2,W3,W4,W5,W6,W7,W8,W10 view
    class V8,W9,A1,E2 agile
    class PUB,ANA,RDM,E1,E4,T1 misc
```

![Diagram akar](diagram_akar.png)
