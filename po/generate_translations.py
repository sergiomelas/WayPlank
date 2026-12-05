#!/usr/bin/env python3
#
#  Copyright (C) 2026 Sergio Melas
#  Copyright (C) 2026 史有虎 (IFtiger-hu)
#  Copyright (C) 2026 Renate Schwiedernoch
#  Copyright (C) 2026 Michailo Buchko
#  Copyright (C) 2026 sfs
#
#  This file is part of WayPlank.
#
#  WayPlank is free software: you can redistribute it and/or modify
#  it under the terms of the GNU General Public License as published by
#  the Free Software Foundation, either version 3 of the License, or
#  (at your option) any later version.
#
#  WayPlank is distributed in the hope that it will be useful,
#  but WITHOUT ANY WARRANTY; without even the implied warranty of
#  MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
#  GNU General Public License for more details.
#
#  You should have received a copy of the GNU General Public License
#  along with this program.  If not, see <http://www.gnu.org/licenses/>.
#

import os, json, re, subprocess

translations = {
    "(Maximum)": {
        "zh_CN": "(最大)",
        "it": "(Massimo)",
        "es": "(Máximo)",
        "fr": "(Maximum)",
        "ca": "(Màxim)",
        "de": "(Maximum)",
        "uk": "(Максимум)",
        "ru": "(Максимум)"
    },
    "(Minimum)": {
        "zh_CN": "(最小)",
        "it": "(Minimo)",
        "es": "(Mínimo)",
        "fr": "(Minimum)",
        "ca": "(Mínim)",
        "de": "(Minimum)",
        "uk": "(Мінімум)",
        "ru": "(Минимум)"
    },
    "3-Day Forecast": {
        "zh_CN": "未来3天天气预报",
        "it": "Previsioni a 3 giorni",
        "es": "Pronóstico a 3 días",
        "fr": "Prévisions sur 3 jours",
        "ca": "Previsió a 3 dies",
        "de": "3-Tage-Vorhersage",
        "uk": "Прогноз на 3 дні",
        "ru": "Прогноз на 3 дня"
    },
    "A theme named '%s' already exists.\\nDo you want to replace it?": {
        "zh_CN": "已存在名为 '%s' 的主题。\\n是否替换？",
        "it": "Un tema chiamato '%s' esiste già.\\nVuoi sostituirlo?",
        "es": "Ya existe un tema llamado '%s'.\\n¿Desea reemplazarlo?",
        "fr": "Un thème nommé '%s' existe déjà.\\nVoulez-vous le remplacer ?",
        "ca": "Ja existeix un tema anomenat '%s'.\\nVoleu substituir-lo?",
        "de": "Ein Theme mit dem Namen '%s' existiert bereits.\\nMöchten Sie es ersetzen?",
        "uk": "Тема з назвою '%s' вже існує.\\nЗамінити її?",
        "ru": "Тема с именем «%s» уже существует.\nЗаменить её?"
    },
    "A_pplications...": {
        "zh_CN": "窗口与应用(_P)...",
        "it": "A_pplicazioni...",
        "es": "A_plicaciones...",
        "fr": "A_pplications...",
        "ca": "A_plicacions...",
        "de": "_Anwendungen...",
        "uk": "_Програми...",
        "ru": "_Приложения..."
    },
    "About WayPlank": {
        "zh_CN": "关于 WayPlank",
        "it": "Informazioni su WayPlank",
        "es": "Acerca de WayPlank",
        "fr": "À propos de WayPlank",
        "ca": "Quant a WayPlank",
        "de": "Über WayPlank",
        "uk": "Про WayPlank",
        "ru": "О WayPlank"
    },
    "Accordion Auto-Retention": {
        "zh_CN": "折叠抽屉自动保持",
        "it": "Auto-ritenzione a fisarmonica",
        "es": "Auto-retención en acordeón",
        "fr": "Rétention automatique en accordéon",
        "ca": "Autoretenció en acordió",
        "de": "Automatisches Offenhalten des Akkordeons",
        "uk": "Автоутримання акордеона",
        "ru": "Автоудержание выдвижной панели"
    },
    "Adjust display brightness with multi-monitor hardware sync": {
        "zh_CN": "调节屏幕亮度并支持多显示器硬件同步",
        "it": "Regola la luminosità dello schermo con sincronizzazione hardware multimonitor",
        "es": "Ajusta el brillo de pantalla con sincronización hardware multimonitor",
        "fr": "Ajuste la luminosité avec synchronisation matérielle multi-écrans",
        "ca": "Ajusta la brillantor de la pantalla amb sincronització multimonitor",
        "de": "Bildschirmhelligkeit mit Hardware-Synchronisierung für mehrere Monitore anpassen",
        "uk": "Регулювання яскравості дисплея з апаратною синхронізацією кількох моніторів",
        "ru": "Регулировка яркости дисплея с аппаратной синхронизацией нескольких мониторов"
    },
    "Adjust master audio volume up or down": {
        "zh_CN": "调节系统主音量大小",
        "it": "Regola il volume audio principale",
        "es": "Ajusta el volumen de audio principal",
        "fr": "Règle le volume audio principal",
        "ca": "Ajusta el volum d'àudio principal",
        "de": "Hauptlautstärke erhöhen oder verringern",
        "uk": "Збільшити або зменшити загальну гучність звуку",
        "ru": "Увеличение или уменьшение общей громкости звука"
    },
    "Align by Type (Preferences)": {
        "zh_CN": "按类型对齐 (首选项)",
        "it": "Allinea per tipo (Preferenze)",
        "es": "Alinear por tipo (Preferencias)",
        "fr": "Aligner par type (Préférences)",
        "ca": "Alinea per tipus (Preferències)",
        "de": "Nach Typ ausrichten (Einstellungen)",
        "uk": "Вирівнювання за типом (Параметри)",
        "ru": "Выровнять по типу (Параметры)"
    },
    "All Files": {
        "zh_CN": "所有文件",
        "it": "Tutti i file",
        "es": "Todos los archivos",
        "fr": "Tous les fichiers",
        "ca": "Tots els fitxers",
        "de": "Alle Dateien",
        "uk": "Усі файли",
        "ru": "Все файлы"
    },
    "All Icons (integrated)": {
        "zh_CN": "所有图标 (全局集成)",
        "it": "Tutte le Icone (integrato)",
        "es": "Todos los Iconos (integrado)",
        "fr": "Toutes les Icônes (intégré)",
        "ca": "Totes les Icones (integrat)",
        "de": "Alle Symbole (integriert)",
        "uk": "Усі піктограми (вбудовано)",
        "ru": "Все значки (встроенно)"
    },
    "Anticipate Icon Zoom:": {
        "zh_CN": "提前响应图标缩放:",
        "it": "Anticipa zoom icone:",
        "es": "Anticipar zoom de iconos:",
        "fr": "Anticiper le zoom des icônes :",
        "ca": "Anticipa el zoom de les icones:",
        "de": "Symbol-Vergrößerung vorwegnehmen:",
        "uk": "Передбачати збільшення значків:",
        "ru": "Упреждающее увеличение:"
    },
    "Icon Tooltips:": {
        "zh_CN": "图标提示:",
        "it": "Suggerimenti icone:",
        "es": "Descripciones de iconos:",
        "fr": "Info-bulles des icônes :",
        "ca": "Descripcions de les icones:",
        "de": "Symbol-Kurzinfos:",
        "uk": "Підказки піктограм:",
        "ru": "Подсказки значков:"
    },
    "Show a name tooltip when hovering dock icons": {
        "zh_CN": "悬停在程序坞图标上时显示名称提示",
        "it": "Mostra il nome dell'icona quando passi il mouse sulle icone del dock",
        "es": "Mostrar el nombre del icono al pasar el ratón sobre los iconos del dock",
        "fr": "Afficher le nom de l'icône au survol des icônes du dock",
        "ca": "Mostra el nom de la icona en passar el ratolí per sobre de les icones del dock",
        "de": "Beim Überfahren der Dock-Symbole einen Namenshinweis anzeigen",
        "uk": "Показувати назву піктограми при наведенні вказівника на піктограми панелі",
        "ru": "Показывать подсказку с названием при наведении на значки дока"
    },
    "Pinned Accordion:": {
        "zh_CN": "固定应用折叠:",
        "it": "Fisarmonica app fissate:",
        "es": "Acordeón de apps ancladas:",
        "fr": "Accordéon des apps épinglées :",
        "ca": "Acordió d'apps fixades:",
        "de": "Angeheftete Apps einklappen:",
        "uk": "Згортання закріплених програм:"
    },
    "Off": {
        "zh_CN": "关闭",
        "it": "Disattivato",
        "es": "Desactivado",
        "fr": "Désactivé",
        "ca": "Desactivat",
        "de": "Aus",
        "uk": "Вимкнено",
        "ru": "Выкл."
    },
    "Auto-Fit Capacity": {
        "zh_CN": "自动适应容量",
        "it": "Adatta alla capacità",
        "es": "Ajuste automático a la capacidad",
        "fr": "Adapter à la capacité",
        "ca": "Ajusta a la capacitat",
        "de": "Automatisch an Kapazität anpassen",
        "uk": "Автопідбір за місткістю",
        "ru": "Автоподбор по месту"
    },
    "Top Most Used": {
        "zh_CN": "最常用的前 N 个",
        "it": "Più usate (Top N)",
        "es": "Más usadas (Top N)",
        "fr": "Les plus utilisées (Top N)",
        "ca": "Més usades (Top N)",
        "de": "Meistgenutzte (Top N)",
        "uk": "Найуживаніші (Top N)",
        "ru": "Самые используемые"
    },
    "Hide the least used pinned apps behind an expander. Auto-Fit keeps as many as fit on screen, Top Most Used keeps the N most used. Running apps, apps needing attention and apps marked Keep Always Visible always stay. Requires Categorize Items": {
        "zh_CN": "将最少使用的固定应用收起到展开按钮后面。自动适应会保留屏幕能容纳的数量,最常用模式保留最常用的 N 个。正在运行、需要关注或标记为“始终保持可见”的应用始终显示。需要启用“分类项目”",
        "it": "Nasconde dietro un espansore le app fissate meno usate. Adatta alla capacità ne tiene quante ne stanno sullo schermo, Più usate tiene le N più usate. Le app in esecuzione, che richiedono attenzione o marcate «Mantieni sempre visibile» restano sempre. Richiede Categorizza elementi",
        "es": "Oculta tras un expansor las apps ancladas menos usadas. Ajuste automático conserva las que caben en pantalla, Más usadas conserva las N más usadas. Las apps en ejecución, que requieren atención o marcadas como «Mantener siempre visible» siempre permanecen. Requiere Categorizar elementos",
        "fr": "Masque les apps épinglées les moins utilisées derrière un extenseur. Adapter à la capacité en garde autant que l'écran en contient, Les plus utilisées garde les N plus utilisées. Les apps en cours d'exécution, demandant l'attention ou marquées « Toujours visible » restent toujours. Nécessite Catégoriser les éléments",
        "ca": "Amaga darrere d'un expansor les apps fixades menys usades. Ajusta a la capacitat en conserva tantes com càpiguen a la pantalla, Més usades conserva les N més usades. Les apps en execució, que requereixen atenció o marcades com a «Mantén sempre visible» sempre hi són. Requereix Categoritza elements",
        "de": "Blendet die am wenigsten genutzten angehefteten Apps hinter einem Erweiterungssymbol aus. Automatisch behält so viele, wie auf den Bildschirm passen, Meistgenutzte behält die N meistgenutzten. Laufende Apps, Apps mit Aufmerksamkeitsanforderung und als „Immer sichtbar halten“ markierte Apps bleiben immer sichtbar. Erfordert „Elemente kategorisieren“",
        "uk": "Приховує найрідше використовувані закріплені програми за кнопкою розгортання. Автопідбір залишає стільки, скільки вміщується на екрані, Найуживаніші залишає N найуживаніших. Запущені програми, програми, що потребують уваги, та позначені «Завжди видима» завжди залишаються. Потрібне «Категоризувати елементи»"
    },
    "Number of most used pinned apps kept visible": {
        "zh_CN": "保持可见的最常用固定应用数量",
        "it": "Numero di app fissate più usate mantenute visibili",
        "es": "Número de apps ancladas más usadas que permanecen visibles",
        "fr": "Nombre d'apps épinglées les plus utilisées gardées visibles",
        "ca": "Nombre d'apps fixades més usades que es mantenen visibles",
        "de": "Anzahl der meistgenutzten angehefteten Apps, die sichtbar bleiben",
        "uk": "Кількість найуживаніших закріплених програм, що залишаються видимими"
    },
    "Keep Always _Visible": {
        "zh_CN": "始终保持可见(_V)",
        "it": "Mantieni sempre _visibile",
        "es": "Mantener siempre _visible",
        "fr": "Toujours _visible",
        "ca": "Mantén sempre _visible",
        "de": "Immer _sichtbar halten",
        "uk": "Завжди _видима",
        "ru": "Всегда _видимый"
    },
    "Collapse pinned apps": {
        "zh_CN": "收起固定应用",
        "it": "Comprimi app fissate",
        "es": "Contraer apps ancladas",
        "fr": "Réduire les apps épinglées",
        "ca": "Redueix les apps fixades",
        "de": "Angeheftete Apps einklappen",
        "uk": "Згорнути закріплені програми",
        "ru": "Свернуть закреплённые приложения"
    },
    "Hidden pinned apps: %d": {
        "zh_CN": "已隐藏的固定应用: %d",
        "it": "App fissate nascoste: %d",
        "es": "Apps ancladas ocultas: %d",
        "fr": "Apps épinglées masquées : %d",
        "ca": "Apps fixades amagades: %d",
        "de": "Ausgeblendete angeheftete Apps: %d",
        "uk": "Приховані закріплені програми: %d",
        "ru": "Скрытые закреплённые приложения: %d"
    },
    "Print app usage ranking": {
        "zh_CN": "打印应用使用排名",
        "it": "Stampa classifica di utilizzo app",
        "es": "Imprimir ranking de uso de apps",
        "fr": "Afficher le classement d'utilisation des apps",
        "ca": "Imprimeix la classificació d'ús d'apps",
        "de": "App-Nutzungsranking ausgeben",
        "uk": "Вивести рейтинг використання програм",
        "ru": "Вывести рейтинг использования приложений"
    },
    "Print usage score": {
        "zh_CN": "打印使用得分",
        "it": "Stampa punteggio di utilizzo",
        "es": "Imprimir puntuación de uso",
        "fr": "Afficher le score d'utilisation",
        "ca": "Imprimeix la puntuació d'ús",
        "de": "Nutzungswert ausgeben",
        "uk": "Вивести оцінку використання",
        "ru": "Вывести оценку использования"
    },
    "Application": {
        "zh_CN": "应用程序",
        "it": "Applicazione",
        "es": "Aplicación",
        "fr": "Application",
        "ca": "Aplicació",
        "de": "Anwendung",
        "uk": "Програма",
        "ru": "Приложение"
    },
    "Application is running (%d windows)": {
        "zh_CN": "应用程序正在运行 (%d 个窗口)",
        "it": "L'applicazione è in esecuzione (%d finestre)",
        "es": "La aplicación está en ejecución (%d ventanas)",
        "fr": "L'application est en cours d'exécution (%d fenêtres)",
        "ca": "L'aplicació s'està executant (%d finestres)",
        "de": "Anwendung läuft (%d Fenster)",
        "uk": "Програма запущена (вікон: %d)",
        "ru": "Приложение запущено (окон: %d)"
    },
    "Apply": {
        "zh_CN": "应用",
        "it": "Applica",
        "es": "Aplicar",
        "fr": "Appliquer",
        "ca": "Aplica",
        "de": "Anwenden",
        "uk": "Застосувати",
        "ru": "Применить"
    },
    "Are you sure you want to delete the theme '%s'?\\nThis will remove it from ~/.local/share/wayplank/themes/.": {
        "zh_CN": "确定要删除主题 '%s' 吗？\\n此操作将从 ~/.local/share/wayplank/themes/ 中移除该主题。",
        "it": "Sei sicuro di voler eliminare il tema '%s'?\\nVerrà rimosso da ~/.local/share/wayplank/themes/.",
        "es": "¿Seguro que desea eliminar el tema '%s'?\\nSe eliminará de ~/.local/share/wayplank/themes/.",
        "fr": "Voulez-vous vraiment supprimer le thème '%s' ?\\nIl sera supprimé de ~/.local/share/wayplank/themes/.",
        "ca": "Segur que voleu suprimir el tema '%s'?\\nS'eliminarà de ~/.local/share/wayplank/themes/.",
        "de": "Möchten Sie das Theme '%s' wirklich löschen?\\nEs wird aus ~/.local/share/wayplank/themes/ entfernt.",
        "uk": "Справді видалити тему '%s'?\\nЇї буде вилучено з ~/.local/share/wayplank/themes/.",
        "ru": "Удалить тему «%s»?\nОна будет удалена из ~/.local/share/wayplank/themes/."
    },
    "Are you sure you want to log out of this session?": {
        "zh_CN": "确定要退出此会话吗？",
        "it": "Sei sicuro di voler terminare questa sessione?",
        "es": "¿Seguro que desea cerrar esta sesión?",
        "fr": "Voulez-vous vraiment fermer cette session ?",
        "ca": "Segur que voleu tancar aquesta sessió?",
        "de": "Möchten Sie sich wirklich von dieser Sitzung abmelden?",
        "uk": "Справді вийти з цього сеансу?",
        "ru": "Выйти из этого сеанса?"
    },
    "Are you sure you want to log out of your current session?": {
        "zh_CN": "确定要注销当前会话吗？",
        "it": "Sei sicuro di voler terminare la sessione corrente?",
        "es": "¿Seguro que desea cerrar su sesión actual?",
        "fr": "Voulez-vous vraiment fermer votre session actuelle ?",
        "ca": "Segur que voleu tancar la sessió actual?",
        "de": "Möchten Sie sich wirklich von Ihrer aktuellen Sitzung abmelden?",
        "uk": "Справді вийти з поточного сеансу?",
        "ru": "Выйти из текущего сеанса?"
    },
    "Are you sure you want to restart your computer?": {
        "zh_CN": "确定要重启计算机吗？",
        "it": "Sei sicuro di voler riavviare il computer?",
        "es": "¿Seguro que desea reiniciar el ordenador?",
        "fr": "Voulez-vous vraiment redémarrer votre ordinateur ?",
        "ca": "Segur que voleu reiniciar l'ordinador?",
        "de": "Möchten Sie Ihren Computer wirklich neu starten?",
        "uk": "Справді перезавантажити комп'ютер?",
        "ru": "Перезагрузить компьютер?"
    },
    "Are you sure you want to restart your computer? Unsaved changes will be lost.": {
        "zh_CN": "确定要重启计算机吗？未保存的更改将会丢失。",
        "it": "Sei sicuro di voler riavviare il computer? Le modifiche non salvate andranno perse.",
        "es": "¿Seguro que desea reiniciar el ordenador? Se perderán los cambios no guardados.",
        "fr": "Voulez-vous vraiment redémarrer votre ordinateur ? Les modifications non enregistrées seront perdues.",
        "ca": "Segur que voleu reiniciar l'ordinador? Es perdran els canvis no desats.",
        "de": "Möchten Sie Ihren Computer wirklich neu starten? Nicht gespeicherte Änderungen gehen verloren.",
        "uk": "Справді перезавантажити комп'ютер? Незбережені зміни буде втрачено.",
        "ru": "Перезагрузить компьютер? Несохранённые изменения будут потеряны."
    },
    "Are you sure you want to shut down your computer?": {
        "zh_CN": "确定要关闭计算机吗？",
        "it": "Sei sicuro di voler spegnere il computer?",
        "es": "¿Seguro que desea apagar el ordenador?",
        "fr": "Voulez-vous vraiment éteindre votre ordinateur ?",
        "ca": "Segur que voleu apagar l'ordinador?",
        "de": "Möchten Sie Ihren Computer wirklich herunterfahren?",
        "uk": "Справді вимкнути комп'ютер?",
        "ru": "Выключить компьютер?"
    },
    "Are you sure you want to turn off your computer? Unsaved changes will be lost.": {
        "zh_CN": "确定要关闭计算机吗？未保存的更改将会丢失。",
        "it": "Sei sicuro di voler spegnere il computer? Le modifiche non salvate andranno perse.",
        "es": "¿Seguro que desea apagar el ordenador? Se perderán los cambios no guardados.",
        "fr": "Voulez-vous vraiment éteindre votre ordinateur ? Les modifications non enregistrées seront perdues.",
        "ca": "Segur que voleu apagar l'ordinador? Es perdran els canvis no desats.",
        "de": "Möchten Sie Ihren Computer wirklich ausschalten? Nicht gespeicherte Änderungen gehen verloren.",
        "uk": "Справді вимкнути комп'ютер? Незбережені зміни буде втрачено.",
        "ru": "Выключить компьютер? Несохранённые изменения будут потеряны."
    },
    "Begins icon magnification as the cursor approaches the dock for a fluid, magnetic feel; disable to strictly pass mouse clicks through to windows positioned immediately behind or above the dock": {
        "zh_CN": "当光标靠近停靠栏时提前开始图标放大，带来流畅磁吸手感；禁用后可严格穿透鼠标点击至紧随停靠栏后方或上方的窗口",
        "it": "Inizia a ingrandire le icone all'avvicinarsi del cursore per un effetto più fluido e magnetico; disabilita per trasmettere rigorosamente tutti i click alle finestre posizionate subito dietro o sopra la dock",
        "es": "Comienza la ampliación de iconos a medida que el cursor se acerca al dock para una sensación fluida y magnética; deshabilítelo para transferir estrictamente los clics del ratón a las ventanas situadas inmediatamente detrás o encima del dock",
        "fr": "Commence à agrandir les icônes à l'approche du curseur pour un effet fluide et magnétique ; désactiver pour transmettre strictement tous les clics de souris aux fenêtres situées immédiatement derrière ou au-dessus du dock",
        "ca": "Comença l'ampliació de les icones a mesura que el cursor s'acosta al dock per a una sensació fluida i magnètica; inhabiliteu-lo per transmetre estrictament els clics del ratolí a les finestres situades immediatament darrere o a sobre del dock",
        "de": "Beginnt mit der Symbolvergrößerung, sobald sich der Mauszeiger dem Dock nähert, für ein flüssiges, magnetisches Gefühl; deaktivieren, um Mausklicks strikt an Fenster direkt hinter oder über dem Dock weiterzuleiten",
        "uk": "Починає збільшувати значки, коли курсор наближається до панелі, створюючи плавне магнітне відчуття; вимкніть, щоб точно передавати клацання миші вікнам, розташованим безпосередньо позаду або над панеллю",
        "ru": "Начинает увеличение значков при приближении курсора к доку для плавного «магнитного» эффекта; отключите, чтобы щелчки мыши строго проходили к окнам, расположенным сразу за доком или над ним"
    },
    "Back": {
        "zh_CN": "返回",
        "it": "Indietro",
        "es": "Atrás",
        "fr": "Retour",
        "ca": "Enrere",
        "de": "Zurück",
        "uk": "Назад",
        "ru": "Назад"
    },
    "Battery": {
        "zh_CN": "电池",
        "it": "Batteria",
        "es": "Batería",
        "fr": "Batterie",
        "ca": "Bateria",
        "de": "Akku",
        "uk": "Акумулятор",
        "ru": "Батарея"
    },
    "Battery: %d%% (%s)": {
        "zh_CN": "电池: %d%% (%s)",
        "it": "Batteria: %d%% (%s)",
        "es": "Batería: %d%% (%s)",
        "fr": "Batterie : %d%% (%s)",
        "ca": "Bateria: %d%% (%s)",
        "de": "Akku: %d%% (%s)",
        "uk": "Акумулятор: %d%% (%s)",
        "ru": "Батарея: %d%% (%s)"
    },
    "Battery: %d%% (Charging)": {
        "zh_CN": "电池: %d%% (充电中)",
        "it": "Batteria: %d%% (In carica)",
        "es": "Batería: %d%% (Cargando)",
        "fr": "Batterie : %d%% (En charge)",
        "ca": "Bateria: %d%% (Carregant)",
        "de": "Akku: %d%% (Lädt)",
        "uk": "Акумулятор: %d%% (заряджається)",
        "ru": "Батарея: %d%% (заряжается)"
    },
    "Battery: %d%% (Full)": {
        "zh_CN": "电池: %d%% (充满)",
        "it": "Batteria: %d%% (Carica)",
        "es": "Batería: %d%% (Llena)",
        "fr": "Batterie : %d%% (Pleine)",
        "ca": "Bateria: %d%% (Plena)",
        "de": "Akku: %d%% (Voll)",
        "uk": "Акумулятор: %d%% (повний)",
        "ru": "Батарея: %d%% (полностью заряжена)"
    },
    "Brightness: %d%%": {
        "zh_CN": "屏幕亮度: %d%%",
        "it": "Luminosità: %d%%",
        "es": "Brillo: %d%%",
        "fr": "Luminosité : %d%%",
        "ca": "Brillantor: %d%%",
        "de": "Helligkeit: %d%%",
        "uk": "Яскравість: %d%%",
        "ru": "Яркость: %d%%"
    },
    "Calendar": {
        "zh_CN": "日历",
        "it": "Calendario",
        "es": "Calendario",
        "fr": "Calendrier",
        "ca": "Calendari",
        "de": "Kalender",
        "uk": "Календар",
        "ru": "Календарь"
    },
    "Cancel": {
        "zh_CN": "取消",
        "it": "Annulla",
        "es": "Cancelar",
        "fr": "Annuler",
        "ca": "Cancel·la",
        "de": "Abbrechen",
        "uk": "Скасувати",
        "ru": "Отмена"
    },
    "Capture Active Window": {
        "zh_CN": "截取活动窗口",
        "it": "Cattura finestra attiva",
        "es": "Capturar ventana activa",
        "fr": "Capturer la fenêtre active",
        "ca": "Captura la finestra activa",
        "de": "Aktives Fenster aufnehmen",
        "uk": "Захопити активне вікно",
        "ru": "Снимок активного окна"
    },
    "Capture Area / Rectangular...": {
        "zh_CN": "截取选定区域...",
        "it": "Cattura area / rettangolare...",
        "es": "Capturar área / rectangular...",
        "fr": "Capturer une zone / rectangulaire...",
        "ca": "Captura una àrea / rectangular...",
        "de": "Bereich/Rechteck aufnehmen...",
        "uk": "Захопити область / прямокутник...",
        "ru": "Снимок области / прямоугольника..."
    },
    "Capture Entire Screen": {
        "zh_CN": "截取全屏",
        "it": "Cattura l'intero schermo",
        "es": "Capturar toda la pantalla",
        "fr": "Capturer tout l'écran",
        "ca": "Captura tota la pantalla",
        "de": "Gesamten Bildschirm aufnehmen",
        "uk": "Захопити весь екран",
        "ru": "Снимок всего экрана"
    },
    "Change Icon - %s": {
        "zh_CN": "更改图标 - %s",
        "it": "Cambia icona - %s",
        "es": "Cambiar icono - %s",
        "fr": "Changer l'icône - %s",
        "ca": "Canvia la icona - %s",
        "de": "Symbol ändern - %s",
        "uk": "Змінити піктограму — %s",
        "ru": "Сменить значок - %s"
    },
    "Change _Icon...": {
        "zh_CN": "更改图标(_I)...",
        "it": "Cambia _icona...",
        "es": "Cambiar _icono...",
        "fr": "Changer d'_icône...",
        "ca": "Canvia la _icona...",
        "de": "_Symbol ändern...",
        "uk": "Змінити _піктограму...",
        "ru": "Сменить _значок..."
    },
    "Rename _Shortcut...": {
        "zh_CN": "重命名快捷方式(_S)...",
        "it": "Rinomina _collegamento...",
        "es": "Renombrar _acceso directo...",
        "fr": "Renommer le _raccourci...",
        "ca": "Canvia el nom de l'_accés directe...",
        "de": "_Verknüpfung umbenennen...",
        "uk": "Перейменувати _ярлик...",
        "ru": "Переименовать _ярлык..."
    },
    "Rename Shortcut": {
        "zh_CN": "重命名快捷方式",
        "it": "Rinomina collegamento",
        "es": "Renombrar acceso directo",
        "fr": "Renommer le raccourci",
        "ca": "Canvia el nom de l'accés directe",
        "de": "Verknüpfung umbenennen",
        "uk": "Перейменувати ярлик",
        "ru": "Переименовать ярлык"
    },
    "Custom display name:": {
        "zh_CN": "自定义显示名称：",
        "it": "Nome visualizzato personalizzato:",
        "es": "Nombre mostrado personalizado:",
        "fr": "Nom affiché personnalisé :",
        "ca": "Nom mostrat personalitzat:",
        "de": "Benutzerdefinierter Anzeigename:",
        "uk": "Власна назва для відображення:",
        "ru": "Отображаемое имя:"
    },
    "Default: %s": {
        "zh_CN": "默认：%s",
        "it": "Predefinito: %s",
        "es": "Predeterminado: %s",
        "fr": "Par défaut : %s",
        "ca": "Per defecte: %s",
        "de": "Standard: %s",
        "uk": "Типово: %s",
        "ru": "По умолчанию: %s"
    },
    "Reset _Default": {
        "zh_CN": "恢复默认(_D)",
        "it": "Ripristina _predefinito",
        "es": "Restablecer _predeterminado",
        "fr": "Réinitialiser par _défaut",
        "ca": "Restableix per _defecte",
        "de": "_Standard wiederherstellen",
        "uk": "Скинути до _типового",
        "ru": "Сбросить по _умолчанию"
    },
    "_Rename": {
        "zh_CN": "重命名(_R)",
        "it": "_Rinomina",
        "es": "_Renombrar",
        "fr": "_Renommer",
        "ca": "_Canvia el nom",
        "de": "_Umbenennen",
        "uk": "_Перейменувати",
        "ru": "_Переименовать"
    },
    "Checking weather...": {
        "zh_CN": "正在获取天气...",
        "it": "Verifica meteo in corso...",
        "es": "Consultando el tiempo...",
        "fr": "Vérification de la météo...",
        "ca": "S'està comprovant el temps...",
        "de": "Wetter wird geprüft...",
        "uk": "Перевірка погоди...",
        "ru": "Проверка погоды..."
    },
    "Choose a custom image file (PNG, SVG, ICO) from disk": {
        "zh_CN": "从磁盘选择自定义图像文件 (PNG, SVG, ICO)",
        "it": "Scegli un'immagine personalizzata (PNG, SVG, ICO) dal disco",
        "es": "Elija una imagen personalizada (PNG, SVG, ICO) del disco",
        "fr": "Choisir une image personnalisée (PNG, SVG, ICO) sur le disque",
        "ca": "Trieu una imatge personalitzada (PNG, SVG, ICO) del disc",
        "de": "Benutzerdefinierte Bilddatei (PNG, SVG, ICO) vom Datenträger auswählen",
        "uk": "Виберіть власний файл зображення (PNG, SVG, ICO) на диску",
        "ru": "Выбор собственного файла изображения (PNG, SVG, ICO) на диске"
    },
    "Choose system icon or custom image for any launcher or folder drawer": {
        "zh_CN": "为启动器或文件夹抽屉选择系统图标或自定义图像",
        "it": "Scegli un'icona di sistema o un'immagine per lanciatori o cartelle",
        "es": "Elija icono del sistema o imagen personalizada para lanzadores o carpetas",
        "fr": "Choisir une icône système ou image pour les lanceurs ou dossiers",
        "ca": "Trieu una icona de sistema o imatge per a llançadors o carpetes",
        "de": "Systemsymbol oder benutzerdefiniertes Bild für jeden Starter oder Ordner auswählen",
        "uk": "Виберіть системну піктограму або власне зображення для будь-якого запускача чи шухляди-теки",
        "ru": "Выбор системного значка или собственного изображения для любого значка запуска или выдвижной папки"
    },
    "City / Location:": {
        "zh_CN": "城市 / 位置:",
        "it": "Città / Posizione:",
        "es": "Ciudad / Ubicación:",
        "fr": "Ville / Lieu :",
        "ca": "Ciutat / Ubicació:",
        "de": "Stadt / Standort:",
        "uk": "Місто / місцезнаходження:",
        "ru": "Город / местоположение:"
    },
    "Clear location (re-detect via IP)": {
        "zh_CN": "清除位置 (重新通过 IP 检测)",
        "it": "Azzera posizione (rileva da IP)",
        "es": "Borrar ubicación (detectar por IP)",
        "fr": "Effacer l'emplacement (redétecter par IP)",
        "ca": "Neteja la ubicació (redetecta per IP)",
        "de": "Standort löschen (erneut über IP ermitteln)",
        "uk": "Очистити місцезнаходження (визначити повторно за IP)",
        "ru": "Очистить местоположение (определить заново по IP)"
    },
    "Clear sky": {
        "zh_CN": "晴朗",
        "it": "Sereno",
        "es": "Cielo despejado",
        "fr": "Ciel dégagé",
        "ca": "Cel serè",
        "de": "Klarer Himmel",
        "uk": "Ясно",
        "ru": "Ясно"
    },
    "Click to expand": {
        "zh_CN": "点击展开",
        "it": "Fai clic per espandere",
        "es": "Haga clic para expandir",
        "fr": "Cliquer pour agrandir",
        "ca": "Feu clic per expandir",
        "de": "Klicken zum Erweitern",
        "uk": "Натисніть, щоб розгорнути",
        "ru": "Нажмите, чтобы развернуть"
    },
    "Clock": {
        "zh_CN": "时钟",
        "it": "Orologio",
        "es": "Reloj",
        "fr": "Horloge",
        "ca": "Rellotge",
        "de": "Uhr",
        "uk": "Годинник",
        "ru": "Часы"
    },
    "Close": {
        "zh_CN": "关闭",
        "it": "Chiudi",
        "es": "Cerrar",
        "fr": "Fermer",
        "ca": "Tanca",
        "de": "Schließen",
        "uk": "Закрити",
        "ru": "Закрыть"
    },
    "Close _All": {
        "zh_CN": "全部关闭(_A)",
        "it": "Chiudi _tutti",
        "es": "Cerrar _todos",
        "fr": "Tout _fermer",
        "ca": "Tanca-ho _tot",
        "de": "_Alle schließen",
        "uk": "Закрити _всі",
        "ru": "Закрыть _все"
    },
    "Confirm Session Action": {
        "zh_CN": "确认会话操作",
        "it": "Conferma azione sessione",
        "es": "Confirmar acción de sesión",
        "fr": "Confirmer l'action de session",
        "ca": "Confirma l'acció de la sessió",
        "de": "Sitzungsaktion bestätigen",
        "uk": "Підтвердьте дію із сеансом",
        "ru": "Подтверждение действия сеанса"
    },
    "Connected": {
        "zh_CN": "已连接",
        "it": "Connesso",
        "es": "Conectado",
        "fr": "Connecté",
        "ca": "Connectat",
        "de": "Verbunden",
        "uk": "Підключено",
        "ru": "Подключено"
    },
    "Controls where the Preferences icon and system control menu appear on the dock": {
        "zh_CN": "控制偏好设置图标及系统控制菜单在停靠栏上的显示位置",
        "it": "Controlla dove compaiono l'icona delle Preferenze e il menu di controllo di sistema sulla dock",
        "es": "Controla dónde aparecen el icono de Preferencias y el menú de control del sistema en el dock",
        "fr": "Contrôle où l'icône Préférences et le menu de contrôle système apparaissent sur le dock",
        "ca": "Controla on apareixen la icona de Preferències i el menú de control del sistema al dock",
        "de": "Steuert, wo das Einstellungssymbol und das Systemsteuerungsmenü im Dock angezeigt werden",
        "uk": "Визначає, де на доці показуються піктограма параметрів та системне меню керування",
        "ru": "Определяет, где в доке располагаются значок параметров и системное меню"
    },
    "Copy _IP Address": {
        "zh_CN": "复制 IP 地址(_I)",
        "it": "Copia indirizzo _IP",
        "es": "Copiar dirección _IP",
        "fr": "Copier l'adresse _IP",
        "ca": "Copia l'adreça _IP",
        "de": "_IP-Adresse kopieren",
        "uk": "Копіювати _IP-адресу",
        "ru": "Копировать _IP-адрес"
    },
    "Ctrl + Alt + Shift + Right Click": {
        "zh_CN": "Ctrl + Alt + Shift + 右键单击",
        "it": "Ctrl + Alt + Maiusc + Clic destro",
        "es": "Ctrl + Alt + Mayús + Clic derecho",
        "fr": "Ctrl + Alt + Maj + Clic droit",
        "ca": "Ctrl + Alt + Maj + Clic dret",
        "de": "Strg + Alt + Umschalt + Rechtsklick",
        "uk": "Ctrl + Alt + Shift + клацання правою кнопкою",
        "ru": "Ctrl + Alt + Shift + правый щелчок"
    },
    "Ctrl + Mouse Scroll Down": {
        "zh_CN": "Ctrl + 滚轮向下",
        "it": "Ctrl + Rotellina giù",
        "es": "Ctrl + Rueda del ratón abajo",
        "fr": "Ctrl + Molette bas",
        "ca": "Ctrl + Roda avall",
        "de": "Strg + Mausrad nach unten",
        "uk": "Ctrl + прокручування колеса вниз",
        "ru": "Ctrl + прокрутка вниз"
    },
    "Ctrl + Mouse Scroll Up": {
        "zh_CN": "Ctrl + 滚轮向上",
        "it": "Ctrl + Rotellina su",
        "es": "Ctrl + Rueda del ratón arriba",
        "fr": "Ctrl + Molette haut",
        "ca": "Ctrl + Roda amunt",
        "de": "Strg + Mausrad nach oben",
        "uk": "Ctrl + прокручування колеса вгору",
        "ru": "Ctrl + прокрутка вверх"
    },
    "Ctrl + Right Click": {
        "zh_CN": "Ctrl + 右键单击",
        "it": "Ctrl + Clic destro",
        "es": "Ctrl + Clic derecho",
        "fr": "Ctrl + Clic droit",
        "ca": "Ctrl + Clic dret",
        "de": "Strg + Rechtsklick",
        "uk": "Ctrl + клацання правою кнопкою",
        "ru": "Ctrl + правый щелчок"
    },
    "Cycle between all open windows of this application": {
        "zh_CN": "在当前应用程序的所有打开窗口之间循环切换",
        "it": "Scorri tra tutte le finestre aperte di questa applicazione",
        "es": "Alternar entre todas las ventanas abiertas de esta aplicación",
        "fr": "Parcourir toutes les fenêtres ouvertes de cette application",
        "ca": "Alterna entre totes les finestres obertes d'aquesta aplicació",
        "de": "Zwischen allen geöffneten Fenstern dieser Anwendung wechseln",
        "uk": "Перемикатися між усіма відкритими вікнами цієї програми",
        "ru": "Переключение между всеми открытыми окнами этого приложения"
    },
    "Decrease dock icon size dynamically in real-time": {
        "zh_CN": "实时动态缩小 Dock 图标大小",
        "it": "Riduci dinamicamente la dimensione delle icone in tempo reale",
        "es": "Reduce el tamaño de los iconos dinámicamente en tiempo real",
        "fr": "Réduit dynamiquement la taille des icônes en temps réel",
        "ca": "Redueix dinàmicament la mida de les icones en temps real",
        "de": "Dock-Symbolgröße dynamisch in Echtzeit verringern",
        "uk": "Динамічно зменшувати розмір піктограм дока в реальному часі",
        "ru": "Уменьшение размера значков дока в реальном времени"
    },
    "Dedicated Icon (on dock)": {
        "zh_CN": "专属图标 (停靠栏常驻)",
        "it": "Icona Dedicata (sulla dock)",
        "es": "Icono Dedicado (en el dock)",
        "fr": "Icône Dédiée (sur le dock)",
        "ca": "Icona Dedicada (al dock)",
        "de": "Eigenes Symbol (im Dock)",
        "uk": "Окрема піктограма (на доці)",
        "ru": "Отдельный значок (в доке)"
    },
    "Delete user theme '%s'": {
        "zh_CN": "删除用户主题 '%s'",
        "it": "Elimina tema utente '%s'",
        "es": "Eliminar tema de usuario '%s'",
        "fr": "Supprimer le thème utilisateur '%s'",
        "ca": "Suprimeix el tema d'usuari '%s'",
        "de": "Benutzer-Theme '%s' löschen",
        "uk": "Видалити користувацьку тему '%s'",
        "ru": "Удалить пользовательскую тему «%s»"
    },
    "Detecting location...": {
        "zh_CN": "正在定位...",
        "it": "Rilevamento posizione...",
        "es": "Detectando ubicación...",
        "fr": "Détection de l'emplacement...",
        "ca": "S'està detectant la ubicació...",
        "de": "Standort wird ermittelt...",
        "uk": "Визначення місцезнаходження...",
        "ru": "Определение местоположения..."
    },
    "Developer _Tools": {
        "zh_CN": "开发者工具(_T)",
        "it": "Strumenti di _sviluppo",
        "es": "Herramientas de _desarrollo",
        "fr": "Outils de _développement",
        "ca": "Eines de _desenvolupament",
        "de": "Entwickler_werkzeuge",
        "uk": "_Засоби розробника",
        "ru": "Инструменты _разработчика"
    },
    "Device '%s' has been safely unmounted.": {
        "zh_CN": "设备 '%s' 已成功安全卸载。",
        "it": "Il dispositivo '%s' è stato smontato in sicurezza.",
        "es": "El dispositivo '%s' se ha desmontado de forma segura.",
        "fr": "Le périphérique '%s' a été démonté en toute sécurité.",
        "ca": "El dispositiu '%s' s'ha desmuntat de manera segura.",
        "de": "Gerät '%s' wurde sicher ausgehängt.",
        "uk": "Пристрій '%s' безпечно відключено.",
        "ru": "Устройство «%s» безопасно отключено."
    },
    "Digital Clock": {
        "zh_CN": "数字时钟",
        "it": "Orologio digitale",
        "es": "Reloj digital",
        "fr": "Horloge numérique",
        "ca": "Rellotge digital",
        "de": "Digitale Uhr",
        "uk": "Цифровий годинник",
        "ru": "Цифровые часы"
    },
    "Display floating Cairo preview cards with live window thumbnails": {
        "zh_CN": "展开悬浮 Cairo 多窗口平铺卡片与实时缩略图",
        "it": "Mostra schede di anteprima Cairo fluttuanti con miniature dal vivo",
        "es": "Muestra tarjetas flotantes de previsualización Cairo con miniaturas en vivo",
        "fr": "Affiche les cartes de prévisualisation Cairo avec miniatures en direct",
        "ca": "Mostra targetes de previsualització Cairo flotants amb miniatures en viu",
        "de": "Schwebende Cairo-Vorschaukarten mit Live-Fensterminiaturen anzeigen",
        "uk": "Показувати плаваючі картки попереднього перегляду Cairo з живими мініатюрами вікон",
        "ru": "Показ всплывающих карточек Cairo с живыми миниатюрами окон"
    },
    "Do Not Disturb": {
        "zh_CN": "请勿打扰",
        "it": "Non disturbare",
        "es": "No molestar",
        "fr": "Ne pas déranger",
        "ca": "No molesteu",
        "de": "Nicht stören",
        "uk": "Не турбувати",
        "ru": "Не беспокоить"
    },
    "Docklet": {
        "zh_CN": "Docklet 插件",
        "it": "Docklet",
        "es": "Docklet",
        "fr": "Docklet",
        "ca": "Docklet",
        "de": "Docklet",
        "uk": "Докліт",
        "ru": "Доклет"
    },
    "Docklets": {
        "zh_CN": "插件 / Docklets",
        "it": "Docklet",
        "es": "Docklets",
        "fr": "Docklets",
        "ca": "Docklets",
        "de": "Docklets",
        "uk": "Докліти",
        "ru": "Доклеты"
    },
    "Docklets Only": {
        "zh_CN": "仅小部件",
        "it": "Solo Docklet",
        "es": "Solo Docklets",
        "fr": "Docklets Uniquement",
        "ca": "Només Docklets",
        "de": "Nur Docklets",
        "uk": "Лише докліти",
        "ru": "Только доклеты"
    },
    "Docklets Only (with fallback)": {
        "zh_CN": "仅小部件 (带回退)",
        "it": "Solo Docklet (con fallback)",
        "es": "Solo Docklets (con reserva)",
        "fr": "Docklets Uniquement (avec repli)",
        "ca": "Només Docklets (amb reserva)",
        "de": "Nur Docklets (mit Ausweichoption)",
        "uk": "Лише докліти (з запасним варіантом)",
        "ru": "Только доклеты (с запасным вариантом)"
    },
    "Drag & Drop": {
        "zh_CN": "拖拽交互 (Drag & Drop)",
        "it": "Trascina e rilascia",
        "es": "Arrastrar y soltar",
        "fr": "Glisser-déposer",
        "ca": "Arrossega i deixa anar",
        "de": "Drag & Drop",
        "uk": "Перетягування",
        "ru": "Перетаскивание"
    },
    "Drag icon along dock (Categorized)": {
        "zh_CN": "沿停靠栏拖动图标 (分类排序模式)",
        "it": "Trascina icona lungo il dock (Categorizzato)",
        "es": "Arrastra icono por el dock (Categorizado)",
        "fr": "Glisser l'icône le long du dock (Catégorisé)",
        "ca": "Arrossega la icona pel dock (Categoritzat)",
        "de": "Symbol entlang des Docks ziehen (Kategorisiert)",
        "uk": "Перетягування піктограми вздовж дока (за категоріями)",
        "ru": "Перетаскивание значка вдоль дока (по категориям)"
    },
    "Drag icon along dock (Free Mode)": {
        "zh_CN": "沿停靠栏拖动图标 (自由排序模式)",
        "it": "Trascina icona lungo il dock (Modalità libera)",
        "es": "Arrastra icono por el dock (Modo libre)",
        "fr": "Glisser l'icône le long du dock (Mode libre)",
        "ca": "Arrossega la icona pel dock (Mode lliure)",
        "de": "Symbol entlang des Docks ziehen (Freier Modus)",
        "uk": "Перетягування піктограми вздовж дока (вільний режим)",
        "ru": "Перетаскивание значка вдоль дока (свободный режим)"
    },
    "Drag icon off dock": {
        "zh_CN": "将图标拖出停靠栏",
        "it": "Trascina icona fuori dal dock",
        "es": "Arrastra icono fuera del dock",
        "fr": "Glisser l'icône hors du dock",
        "ca": "Arrossega la icona fora del dock",
        "de": "Symbol aus dem Dock ziehen",
        "uk": "Перетягнути піктограму за межі дока",
        "ru": "Перетаскивание значка за пределы дока"
    },
    "Drawer stays open during menus & dialogs; full countdown (0.5s–20s) restarts on close": {
        "zh_CN": "菜单与弹窗激活期间抽屉保持常开；弹窗关闭后完整倒计时 (0.5s–20s) 自动重启",
        "it": "Il cassetto resta aperto durante menu e finestre; il conto alla rovescia (0.5s–20s) riparte alla chiusura",
        "es": "El cajón permanece abierto durante menús y diálogos; la cuenta regresiva (0.5s–20s) se reinicia al cerrar",
        "fr": "Le tiroir reste ouvert pendant les menus et boîtes de dialogue ; le compte à rebours (0,5s–20s) reprend à la fermeture",
        "ca": "El calaix es manté obert durant menús i diàlegs; el compte enrere complet (0,5s–20s) es reinicia en tancar",
        "de": "Die Schublade bleibt während Menüs und Dialogen geöffnet; der vollständige Countdown (0,5 s–20 s) startet nach dem Schließen neu",
        "uk": "Шухляда залишається відкритою під час меню та діалогів; повний відлік (0,5–20 с) починається знову після закриття",
        "ru": "Панель остаётся открытой во время меню и диалогов; полный отсчёт (0,5–20 с) перезапускается после закрытия"
    },
    "Drizzle": {
        "zh_CN": "毛毛雨",
        "it": "Pioggerella",
        "es": "Llovizna",
        "fr": "Bruine",
        "ca": "Plugim",
        "de": "Nieselregen",
        "uk": "Мряка",
        "ru": "Морось"
    },
    "Drop .desktop or folder": {
        "zh_CN": "拖放 .desktop 启动器或文件夹",
        "it": "Rilascia file .desktop o cartella",
        "es": "Soltar .desktop o carpeta",
        "fr": "Déposer un .desktop ou dossier",
        "ca": "Deixa anar .desktop o carpeta",
        "de": ".desktop-Datei oder Ordner ablegen",
        "uk": "Перетягніть .desktop або теку",
        "ru": "Бросить .desktop или папку"
    },
    "Drop applications or files here": {
        "zh_CN": "拖放应用或文件至此",
        "it": "Rilascia qui applicazioni o file",
        "es": "Suelte aplicaciones o archivos aquí",
        "fr": "Déposer des applications ou des fichiers ici",
        "ca": "Deixeu anar aplicacions o fitxers aquí",
        "de": "Anwendungen oder Dateien hier ablegen",
        "uk": "Перетягніть сюди програми чи файли",
        "ru": "Перетащите сюда приложения или файлы"
    },
    "Drop file on app icon": {
        "zh_CN": "拖放文件至应用图标",
        "it": "Rilascia file sull'icona dell'app",
        "es": "Soltar archivo en el icono de la app",
        "fr": "Déposer un fichier sur l'icône",
        "ca": "Deixa anar fitxer sobre la icona",
        "de": "Datei auf Anwendungssymbol ablegen",
        "uk": "Перетягніть файл на піктограму програми",
        "ru": "Бросить файл на значок приложения"
    },
    "Drop http:// or https:// URL onto browser icon to open in new tab": {
        "zh_CN": "将 http:// 或 https:// 网址拖放至浏览器图标直接在新标签页中打开",
        "it": "Rilascia un URL http:// o https:// sull'icona del browser per aprirlo in una nuova scheda",
        "es": "Suelta una URL http:// o https:// sobre el navegador para abrir en nueva pestaña",
        "fr": "Déposer une URL http:// ou https:// sur le navigateur pour l'ouvrir dans un nouvel onglet",
        "ca": "Deixa anar un URL http:// o https:// a la icona del navegador per obrir-lo en una pestanya nova",
        "de": "Eine http://- oder https://-Adresse auf das Browsersymbol ziehen, um sie in einem neuen Tab zu öffnen",
        "uk": "Перетягніть URL http:// або https:// на піктограму браузера, щоб відкрити в новій вкладці",
        "ru": "Бросьте адрес http:// или https:// на значок браузера, чтобы открыть его в новой вкладке"
    },
    "Drop to add to dock": {
        "zh_CN": "松手固定至 Dock",
        "it": "Rilascia per aggiungere al dock",
        "es": "Soltar para añadir al dock",
        "fr": "Déposer pour ajouter au dock",
        "ca": "Deixa anar per afegir al dock",
        "de": "Ablegen, um zum Dock hinzuzufügen",
        "uk": "Відпустіть, щоб додати до дока",
        "ru": "Перетащите, чтобы добавить в док"
    },
    "Drop to copy into %s": {
        "zh_CN": "松手复制到 %s",
        "it": "Rilascia per copiare in %s",
        "es": "Soltar para copiar en %s",
        "fr": "Déposer pour copier dans %s",
        "ca": "Deixa anar per copiar a %s",
        "de": "Ablegen, um nach %s zu kopieren",
        "uk": "Відпустіть, щоб скопіювати до %s",
        "ru": "Перетащите, чтобы скопировать в %s"
    },
    "Drop to open with %s": {
        "zh_CN": "松手使用 %s 打开",
        "it": "Rilascia per aprire con %s",
        "es": "Soltar para abrir con %s",
        "fr": "Déposer pour ouvrir avec %s",
        "ca": "Deixa anar per obrir amb %s",
        "de": "Ablegen, um mit %s zu öffnen",
        "uk": "Відпустіть, щоб відкрити в %s",
        "ru": "Перетащите, чтобы открыть в %s"
    },
    "Drop web URL on browser": {
        "zh_CN": "拖放网页 URL 至浏览器",
        "it": "Rilascia URL web sul browser",
        "es": "Soltar URL web en el navegador",
        "fr": "Déposer une URL sur le navigateur",
        "ca": "Deixa anar URL web al navegador",
        "de": "Web-URL auf Browser ablegen",
        "uk": "Перетягніть веб-адресу на браузер",
        "ru": "Бросить веб-адрес на браузер"
    },
    "Dynamic Counterpart Swapping": {
        "zh_CN": "动态明暗对偶主题切换",
        "it": "Scambio dinamico tema chiaro/scuro",
        "es": "Cambio dinámico claro/oscuro",
        "fr": "Basculement dynamique clair/sombre",
        "ca": "Canvi dinàmic clar/fosc",
        "de": "Dynamischer Wechsel zwischen Hell- und Dunkelmodus",
        "uk": "Динамічне перемикання світлої/темної теми",
        "ru": "Динамическая замена парной темы"
    },
    "Dynamic zoom, overflow scrolling, theme management and developer tools": {
        "zh_CN": "动态悬浮缩放、超限平滑翻页、实时主题管理器与开发者调试工具",
        "it": "Zoom dinamico, scorrimento per overflow, gestione temi e strumenti di sviluppo",
        "es": "Zoom dinámico, desplazamiento por desbordamiento, gestión de temas y herramientas de desarrollo",
        "fr": "Zoom dynamique, défilement par débordement, gestion des thèmes et outils de développement",
        "ca": "Zoom dinàmic, desplaçament per desbordament, gestió de temes i eines de desenvolupador",
        "de": "Dynamischer Zoom, Überlauf-Scrollen, Theme-Verwaltung und Entwicklerwerkzeuge",
        "uk": "Динамічне масштабування, прокручування при переповненні, керування темами та засоби розробника",
        "ru": "Динамическое масштабирование, прокрутка при переполнении, управление темами и инструменты разработчика"
    },
    "Eject '%s'": {
        "zh_CN": "弹出 '%s'",
        "it": "Espelli '%s'",
        "es": "Expulsar '%s'",
        "fr": "Éjecter '%s'",
        "ca": "Expulsa '%s'",
        "de": "'%s' auswerfen",
        "uk": "Витягти '%s'",
        "ru": "Извлечь «%s»"
    },
    "Eject All Devices": {
        "zh_CN": "弹出所有设备",
        "it": "Espelli tutti i dispositivi",
        "es": "Expulsar todos los dispositivos",
        "fr": "Éjecter tous les périphériques",
        "ca": "Expulsa tots els dispositius",
        "de": "Alle Geräte auswerfen",
        "uk": "Витягти всі пристрої",
        "ru": "Извлечь все устройства"
    },
    "Empty": {
        "zh_CN": "空",
        "it": "Vuoto",
        "es": "Vacío",
        "fr": "Vide",
        "ca": "Buit",
        "de": "Leer",
        "uk": "Порожньо",
        "ru": "Пусто"
    },
    "Empty Folder": {
        "zh_CN": "空文件夹",
        "it": "Cartella vuota",
        "es": "Carpeta vacía",
        "fr": "Dossier vide",
        "ca": "Carpeta buida",
        "de": "Leerer Ordner",
        "uk": "Порожня тека",
        "ru": "Пустая папка"
    },
    "Ethernet: %s": {
        "zh_CN": "有线网络: %s",
        "it": "Ethernet: %s",
        "es": "Ethernet: %s",
        "fr": "Ethernet : %s",
        "ca": "Ethernet: %s",
        "de": "Ethernet: %s",
        "uk": "Ethernet: %s",
        "ru": "Ethernet: %s"
    },
    "Ethernet: %s - %s": {
        "zh_CN": "有线网络: %s - %s",
        "it": "Ethernet: %s - %s",
        "es": "Ethernet: %s - %s",
        "fr": "Ethernet : %s - %s",
        "ca": "Ethernet: %s - %s",
        "de": "Ethernet: %s - %s",
        "uk": "Ethernet: %s - %s",
        "ru": "Ethernet: %s - %s"
    },
    "Virtual: %s": {
        "zh_CN": "虚拟网络: %s",
        "it": "Virtuale: %s",
        "es": "Virtual: %s",
        "fr": "Virtuel : %s",
        "ca": "Virtual: %s",
        "de": "Virtuell: %s",
        "uk": "Віртуальна: %s",
        "ru": "Виртуальная: %s"
    },
    "Virtual: %s - %s": {
        "zh_CN": "虚拟网络: %s - %s",
        "it": "Virtuale: %s - %s",
        "es": "Virtual: %s - %s",
        "fr": "Virtuel : %s - %s",
        "ca": "Virtual: %s - %s",
        "de": "Virtuell: %s - %s",
        "uk": "Віртуальна: %s - %s",
        "ru": "Виртуальная: %s - %s"
    },
    "Gateway": {
        "zh_CN": "网关",
        "it": "Gateway",
        "es": "Puerta de enlace",
        "fr": "Passerelle",
        "ca": "Passarel·la",
        "de": "Gateway",
        "uk": "Шлюз",
        "ru": "Шлюз"
    },
    "Click to copy IP address": {
        "zh_CN": "点击复制 IP 地址",
        "it": "Clicca per copiare l'indirizzo IP",
        "es": "Haz clic para copiar la dirección IP",
        "fr": "Cliquer pour copier l'adresse IP",
        "ca": "Fes clic per copiar l'adreça IP",
        "de": "Klicken, um die IP-Adresse zu kopieren",
        "uk": "Натисніть, щоб скопіювати IP-адресу",
        "ru": "Нажмите, чтобы скопировать IP-адрес"
    },
    "Feels like %d%s": {
        "zh_CN": "体感温度 %d%s",
        "it": "Percepita %d%s",
        "es": "Sensación térmica %d%s",
        "fr": "Ressenti %d%s",
        "ca": "Sensació de %d%s",
        "de": "Gefühlt %d%s",
        "uk": "Відчувається як %d%s",
        "ru": "Ощущается как %d%s"
    },
    "Fits on screen without shrinking (limit: %dpx)": {
        "zh_CN": "在不缩小的情况下完全适应屏幕 (容纳上限: %dpx)",
        "it": "Entra nello schermo senza rimpicciolirsi (limite: %dpx)",
        "es": "Cabe en pantalla sin encogerse (límite: %dpx)",
        "fr": "Tient sur l'écran sans rétrécissement (limite : %dpx)",
        "ca": "Cap a la pantalla sense reducció (límit: %dpx)",
        "de": "Passt ohne Verkleinerung auf den Bildschirm (Grenze: %d Pixel)",
        "uk": "Вміщується на екрані без зменшення (ліміт: %d пікс.)",
        "ru": "Помещается на экране без уменьшения (предел: %d пикс.)"
    },
    "Focus the next open window of this application": {
        "zh_CN": "顺次聚焦该应用的下一个打开窗口",
        "it": "Focalizza la finestra successiva di questa applicazione",
        "es": "Enfoca la siguiente ventana abierta de esta aplicación",
        "fr": "Active la fenêtre suivante de cette application",
        "ca": "Enfoca la finestra següent d'aquesta aplicació",
        "de": "Zum nächsten geöffneten Fenster dieser Anwendung wechseln",
        "uk": "Перейти до наступного відкритого вікна цієї програми",
        "ru": "Фокус на следующем открытом окне этого приложения"
    },
    "Foggy": {
        "zh_CN": "有雾",
        "it": "Nebbia",
        "es": "Niebla",
        "fr": "Brouillard",
        "ca": "Boira",
        "de": "Nebelig",
        "uk": "Туман",
        "ru": "Туман"
    },
    "Folder": {
        "zh_CN": "文件夹",
        "it": "Cartella",
        "es": "Carpeta",
        "fr": "Dossier",
        "ca": "Carpeta",
        "de": "Ordner",
        "uk": "Тека",
        "ru": "Папка"
    },
    "Force launch a NEW instance of the application": {
        "zh_CN": "强制启动该应用程序的新实例",
        "it": "Forza l'avvio di una NUOVA istanza dell'applicazione",
        "es": "Forzar inicio de una NUEVA instancia",
        "fr": "Forcer le lancement d'une NOUVELLE instance",
        "ca": "Força l'inici d'una NOVA instància",
        "de": "Neue Instanz der Anwendung erzwingen",
        "uk": "Примусово запустити НОВИЙ екземпляр програми",
        "ru": "Принудительный запуск НОВОГО экземпляра приложения"
    },
    "Freely reorder launchers, docklets, and folders anywhere on the dock": {
        "zh_CN": "在停靠栏任意位置自由拖拽重排启动器、插件和文件夹",
        "it": "Riordina liberamente lanciatori, docklet e cartelle ovunque nel dock",
        "es": "Reordena libremente lanzadores, docklets y carpetas en el dock",
        "fr": "Réorganisez librement lanceurs, docklets et dossiers sur le dock",
        "ca": "Reordena lliurement llançadors, docklets i carpetes a qualsevol lloc del dock",
        "de": "Starter, Docklets und Ordner beliebig im Dock neu anordnen",
        "uk": "Вільно впорядковуйте запускачі, докліти та теки в будь-якому місці дока",
        "ru": "Свободное перемещение значков запуска, доклетов и папок в любое место дока"
    },
    "Freezing drizzle": {
        "zh_CN": "冻毛毛雨",
        "it": "Pioviggine gelata",
        "es": "Llovizna helada",
        "fr": "Bruine verglaçante",
        "ca": "Plugim gebrador",
        "de": "Gefrierender Nieselregen",
        "uk": "Крижана мряка",
        "ru": "Ледяная морось"
    },
    "Freezing rain": {
        "zh_CN": "冻雨",
        "it": "Pioggia gelata",
        "es": "Lluvia helada",
        "fr": "Pluie verglaçante",
        "ca": "Pluja gebradora",
        "de": "Gefrierender Regen",
        "uk": "Крижаний дощ",
        "ru": "Ледяной дождь"
    },
    "Fully supported compositors: %s": {
        "zh_CN": "完全支持的混成器: %s",
        "it": "Compositori pienamente supportati: %s",
        "es": "Compositores totalmente compatibles: %s",
        "fr": "Compositeurs entièrement pris en charge : %s",
        "ca": "Compositors plenament compatibles: %s",
        "de": "Vollständig unterstützte Compositoren: %s",
        "uk": "Повністю підтримувані композитори: %s",
        "ru": "Полностью поддерживаемые композиторы: %s"
    },
    "Fully supported compositors: none": {
        "zh_CN": "完全支持的混成器: 无",
        "it": "Compositori pienamente supportati: nessuno",
        "es": "Compositores totalmente compatibles: ninguno",
        "fr": "Compositeurs entièrement pris en charge : aucun",
        "ca": "Compositors plenament compatibles: cap",
        "de": "Vollständig unterstützte Compositoren: keine",
        "uk": "Повністю підтримувані композитори: немає",
        "ru": "Полностью поддерживаемые композиторы: нет"
    },
    "Gateway: %s": {
        "zh_CN": "网关: %s",
        "it": "Gateway: %s",
        "es": "Puerta de enlace: %s",
        "fr": "Passerelle : %s",
        "ca": "Passarel·la: %s",
        "de": "Gateway: %s",
        "uk": "Шлюз: %s",
        "ru": "Шлюз: %s"
    },
    "Heavy rain": {
        "zh_CN": "大雨",
        "it": "Pioggia forte",
        "es": "Lluvia fuerte",
        "fr": "Forte pluie",
        "ca": "Pluja forta",
        "de": "Starker Regen",
        "uk": "Сильний дощ",
        "ru": "Сильный дождь"
    },
    "Heavy snow": {
        "zh_CN": "大雪",
        "it": "Neve forte",
        "es": "Nieve fuerte",
        "fr": "Forte neige",
        "ca": "Neu forta",
        "de": "Starker Schneefall",
        "uk": "Сильний снігопад",
        "ru": "Сильный снег"
    },
    "Help": {
        "zh_CN": "帮助",
        "it": "Aiuto",
        "es": "Ayuda",
        "fr": "Aide",
        "ca": "Ajuda",
        "de": "Hilfe",
        "uk": "Довідка"
    },
    "Hide Dock": {
        "zh_CN": "停靠栏隐藏与避让",
        "it": "Nascondi dock",
        "es": "Ocultar dock",
        "fr": "Masquer le dock",
        "ca": "Amaga el dock",
        "de": "Dock ausblenden",
        "uk": "Сховати док",
        "ru": "Скрывать док"
    },
    "Hover or click to toggle docklet drawer; directional indicators (▸ / ◂ / ▾ / ▴) show state": {
        "zh_CN": "悬停或点击展开/折叠插件抽屉；方向指示箭头 (▸ / ◂ / ▾ / ▴) 实时展示抽屉状态",
        "it": "Passa sopra o fai clic per aprire il cassetto docklet; gli indicatori (▸ / ◂ / ▾ / ▴) mostrano lo stato",
        "es": "Pasa o haz clic para alternar el cajón de docklets; los indicadores (▸ / ◂ / ▾ / ▴) muestran el estado",
        "fr": "Survoler ou cliquer pour basculer le tiroir de docklets ; les flèches (▸ / ◂ / ▾ / ▴) indiquent l'état",
        "ca": "Passa el cursor o fes clic per alternar el calaix del docklet; els indicadors direccionals (▸ / ◂ / ▾ / ▴) mostren l'estat",
        "de": "Mit der Maus darüberfahren oder anklicken, um die Docklet-Schublade umzuschalten; Richtungsanzeigen (▸ / ◂ / ▾ / ▴) zeigen den Status an",
        "uk": "Наведіть курсор або клацніть, щоб перемкнути шухляду доклітів; стрілки (▸ / ◂ / ▾ / ▴) показують стан",
        "ru": "Наведите или щёлкните, чтобы открыть или закрыть панель доклетов; индикаторы направления (▸ / ◂ / ▾ / ▴) показывают состояние"
    },
    "Hover over icon during DND": {
        "zh_CN": "拖拽过程中在图标上悬停",
        "it": "Passa sopra l'icona durante il trascinamento (DND)",
        "es": "Pasa sobre el icono durante el arrastre (DND)",
        "fr": "Survoler l'icône pendant le glisser-déposer",
        "ca": "Passa el cursor sobre la icona durant l'arrossegament",
        "de": "Während Drag-and-Drop über das Symbol fahren",
        "uk": "Наведення курсора на піктограму під час перетягування",
        "ru": "Наведение на значок при перетаскивании"
    },
    "IP: %s": {
        "zh_CN": "IP 地址: %s",
        "it": "IP: %s",
        "es": "IP: %s",
        "fr": "IP : %s",
        "ca": "IP: %s",
        "de": "IP: %s",
        "uk": "IP: %s",
        "ru": "IP: %s"
    },
    "Image Files (*.png, *.svg, *.ico, *.jpg)": {
        "zh_CN": "图像文件 (*.png, *.svg, *.ico, *.jpg)",
        "it": "File immagine (*.png, *.svg, *.ico, *.jpg)",
        "es": "Archivos de imagen (*.png, *.svg, *.ico, *.jpg)",
        "fr": "Fichiers image (*.png, *.svg, *.ico, *.jpg)",
        "ca": "Fitxers d'imatge (*.png, *.svg, *.ico, *.jpg)",
        "de": "Bilddateien (*.png, *.svg, *.ico, *.jpg)",
        "uk": "Файли зображень (*.png, *.svg, *.ico, *.jpg)",
        "ru": "Изображения (*.png, *.svg, *.ico, *.jpg)"
    },
    "Increase dock icon size dynamically in real-time": {
        "zh_CN": "实时动态放大 Dock 图标大小",
        "it": "Aumenta dinamicamente la dimensione delle icone in tempo reale",
        "es": "Aumenta el tamaño de los iconos dinámicamente",
        "fr": "Agrandit dynamiquement les icônes",
        "ca": "Augmenta la mida de les icones dinàmicament",
        "de": "Dock-Symbolgröße dynamisch in Echtzeit erhöhen",
        "uk": "Динамічно збільшувати розмір піктограм дока в реальному часі",
        "ru": "Увеличение размера значков дока в реальном времени"
    },
    "Install Themes": {
        "zh_CN": "安装主题",
        "it": "Installa temi",
        "es": "Instalar temas",
        "fr": "Installer des thèmes",
        "ca": "Instal·la temes",
        "de": "Themes installieren",
        "uk": "Встановити теми",
        "ru": "Установка тем"
    },
    "Install WayPlank Theme": {
        "zh_CN": "安装 WayPlank 主题",
        "it": "Installa tema WayPlank",
        "es": "Instalar tema de WayPlank",
        "fr": "Installer un thème WayPlank",
        "ca": "Instal·la tema de WayPlank",
        "de": "WayPlank-Theme installieren",
        "uk": "Встановлення теми WayPlank",
        "ru": "Установка темы WayPlank"
    },
    "Install theme archives (.zip, .tar.gz) and manage custom dock themes": {
        "zh_CN": "安装主题压缩包 (.zip, .tar.gz) 并管理自定义停靠栏主题",
        "it": "Installa archivi di temi (.zip, .tar.gz) e gestisci temi personalizzati",
        "es": "Instalar temas (.zip, .tar.gz) y gestionar temas personalizados",
        "fr": "Installer des archives de thèmes (.zip, .tar.gz) et gérer les thèmes personnalisés",
        "ca": "Instal·la arxius de temes (.zip, .tar.gz) i gestiona temes personalitzats",
        "de": "Theme-Archive (.zip, .tar.gz) installieren und benutzerdefinierte Dock-Themes verwalten",
        "uk": "Встановлюйте архіви тем (.zip, .tar.gz) та керуйте власними темами дока",
        "ru": "Установка архивов тем (.zip, .tar.gz) и управление собственными темами дока"
    },
    "Interactions and gestures on application icons, drawers and docklets": {
        "zh_CN": "应用程序图标、抽屉及 Docklet 插件的交互与手势指南",
        "it": "Interazioni e gesti su icone di applicazioni, cassetti e docklet",
        "es": "Interacciones y gestos en iconos de aplicaciones, cajones y docklets",
        "fr": "Interactions et gestes sur les icônes d'applications, tiroirs et docklets",
        "ca": "Interaccions i gestos en icones d'aplicacions, calaixos i docklets",
        "de": "Interaktionen und Gesten für Anwendungssymbole, Schubladen und Docklets",
        "uk": "Взаємодії та жести на піктограмах програм, шухлядах і доклітах",
        "ru": "Действия и жесты для значков приложений, выдвижных панелей и доклетов"
    },
    "Launch app; if running, raises or opens Multi-Window Cards": {
        "zh_CN": "启动应用；若已运行，则置顶激活或展开多窗口平铺卡片",
        "it": "Avvia app; se in esecuzione, porta in primo piano o apre le schede multifinestra",
        "es": "Inicia la app; si está abierta, la trae al frente o abre tarjetas multiventana",
        "fr": "Lance l'app ; si ouverte, l'amène au premier plan ou ouvre les cartes multi-fenêtres",
        "ca": "Inicia l'aplicació; si s'executa, passa a primer pla o obre les targetes multifinestra",
        "de": "Anwendung starten; falls sie bereits läuft, wird sie in den Vordergrund gebracht oder die Mehrfensterkarten werden geöffnet",
        "uk": "Запустити програму; якщо вона працює — показати її або відкрити картки кількох вікон",
        "ru": "Запуск приложения; если оно уже запущено — поднимает окно или открывает карточки окон"
    },
    "Left Click": {
        "zh_CN": "左键单击",
        "it": "Clic sinistro",
        "es": "Clic izquierdo",
        "fr": "Clic gauche",
        "ca": "Clic esquerre",
        "de": "Linksklick",
        "uk": "Клацання лівою кнопкою",
        "ru": "Левый щелчок"
    },
    "Left Click (2+ windows)": {
        "zh_CN": "左键单击 (2个及以上窗口)",
        "it": "Clic sinistro (2+ finestre)",
        "es": "Clic izquierdo (2+ ventanas)",
        "fr": "Clic gauche (2+ fenêtres)",
        "ca": "Clic esquerre (2 o més finestres)",
        "de": "Linksklick (2+ Fenster)",
        "uk": "Клацання лівою кнопкою (2+ вікон)",
        "ru": "Левый щелчок (2+ окна)"
    },
    "Left Click on Folder Drawer": {
        "zh_CN": "左键单击文件夹抽屉",
        "it": "Clic sinistro sul cassetto cartelle",
        "es": "Clic izquierdo en el cajón de carpetas",
        "fr": "Clic gauche sur le tiroir de dossiers",
        "ca": "Clic esquerre al calaix de carpetes",
        "de": "Linksklick auf die Ordnerschublade",
        "uk": "Клацання лівою кнопкою на шухляді-теці",
        "ru": "Левый щелчок по выдвижной папке"
    },
    "Loading weather...": {
        "zh_CN": "正在加载天气...",
        "it": "Caricamento meteo...",
        "es": "Cargando el tiempo...",
        "fr": "Chargement de la météo...",
        "ca": "S'està carregant el temps...",
        "de": "Wetter wird geladen...",
        "uk": "Завантаження погоди...",
        "ru": "Загрузка погоды..."
    },
    "Location not found": {
        "zh_CN": "未找到位置",
        "it": "Posizione non trovata",
        "es": "Ubicación no encontrada",
        "fr": "Emplacement introuvable",
        "ca": "No s'ha trobat la ubicació",
        "de": "Standort nicht gefunden",
        "uk": "Місцезнаходження не знайдено",
        "ru": "Местоположение не найдено"
    },
    "Location not found. Please choose from suggestions or leave blank.": {
        "zh_CN": "未找到指定位置。请从候选建议中挑选或留空自动检测。",
        "it": "Posizione non trovata. Scegli dai suggerimenti o lascia vuoto.",
        "es": "Ubicación no encontrada. Elija de las sugerencias o deje en blanco.",
        "fr": "Emplacement introuvable. Choisissez parmi les suggestions ou laissez vide.",
        "ca": "No s'ha trobat la ubicació. Trieu de les suggerències o deixeu-ho en blanc.",
        "de": "Standort nicht gefunden. Bitte wählen Sie einen Vorschlag aus oder lassen Sie das Feld leer.",
        "uk": "Місцезнаходження не знайдено. Виберіть із запропонованих або залиште поле порожнім.",
        "ru": "Местоположение не найдено. Выберите из подсказок или оставьте пустым."
    },
    "Lock Screen": {
        "zh_CN": "锁定屏幕",
        "it": "Blocca schermo",
        "es": "Bloquear pantalla",
        "fr": "Verrouiller l'écran",
        "ca": "Bloca la pantalla",
        "de": "Bildschirm sperren",
        "uk": "Заблокувати екран",
        "ru": "Заблокировать экран"
    },
    "Lock the current session": {
        "zh_CN": "锁定当前桌面会话",
        "it": "Blocca la sessione corrente",
        "es": "Bloquea la sesión actual",
        "fr": "Verrouille la session actuelle",
        "ca": "Bloca la sessió actual",
        "de": "Aktuelle Sitzung sperren",
        "uk": "Заблокувати поточний сеанс",
        "ru": "Заблокировать текущий сеанс"
    },
    "Log Out": {
        "zh_CN": "注销",
        "it": "Termina sessione",
        "es": "Cerrar sesión",
        "fr": "Fermer la session",
        "ca": "Tanca la sessió",
        "de": "Abmelden",
        "uk": "Вийти",
        "ru": "Выйти из сеанса"
    },
    "Log Out of Session?": {
        "zh_CN": "注销当前用户会话？",
        "it": "Terminare la sessione?",
        "es": "¿Cerrar sesión?",
        "fr": "Fermer la session ?",
        "ca": "Voleu tancar la sessió?",
        "de": "Von der Sitzung abmelden?",
        "uk": "Вийти із сеансу?",
        "ru": "Выйти из сеанса?"
    },
    "Log _Out...": {
        "zh_CN": "注销(_O)...",
        "it": "Termina sessi_one...",
        "es": "Cerrar sesió_n...",
        "fr": "_Fermer la session...",
        "ca": "_Tanca la sessió...",
        "de": "_Abmelden...",
        "uk": "_Вийти...",
        "ru": "_Выйти из сеанса..."
    },
    "Log out of the current session": {
        "zh_CN": "退出并注销当前用户会话",
        "it": "Termina la sessione corrente",
        "es": "Cerrar la sesión actual",
        "fr": "Fermer la session actuelle",
        "ca": "Tanca la sessió actual",
        "de": "Von der aktuellen Sitzung abmelden",
        "uk": "Вийти з поточного сеансу",
        "ru": "Выйти из текущего сеанса"
    },
    "Logged in as": {
        "zh_CN": "当前登录用户",
        "it": "Connesso come",
        "es": "Conectado como",
        "fr": "Connecté en tant que",
        "ca": "Connectat com a",
        "de": "Angemeldet als",
        "uk": "Ви увійшли як",
        "ru": "Вход выполнен как"
    },
    "Mainly clear": {
        "zh_CN": "晴间多云",
        "it": "Prevalentemente sereno",
        "es": "Mayormente despejado",
        "fr": "Généralement dégagé",
        "ca": "Principalment clar",
        "de": "Überwiegend klar",
        "uk": "Переважно ясно",
        "ru": "Преимущественно ясно"
    },
    "Media Player": {
        "zh_CN": "媒体播放器",
        "it": "Lettore multimediale",
        "es": "Reproductor multimedia",
        "fr": "Lecteur multimédia",
        "ca": "Reproductor multimèdia",
        "de": "Medienplayer",
        "uk": "Медіапрогравач",
        "ru": "Медиаплеер"
    },
    "Media Player (%s)": {
        "zh_CN": "媒体播放器 (%s)",
        "it": "Lettore multimediale (%s)",
        "es": "Reproductor multimedia (%s)",
        "fr": "Lecteur multimédia (%s)",
        "ca": "Reproductor multimèdia (%s)",
        "de": "Medienplayer (%s)",
        "uk": "Медіапрогравач (%s)",
        "ru": "Медиаплеер (%s)"
    },
    "Media Player (Inactive)": {
        "zh_CN": "媒体播放器 (未激活)",
        "it": "Lettore multimediale (Inattivo)",
        "es": "Reproductor multimedia (Inactivo)",
        "fr": "Lecteur multimédia (Inactif)",
        "ca": "Reproductor multimèdia (inactiu)",
        "de": "Medienplayer (Inaktiv)",
        "uk": "Медіапрогравач (неактивний)",
        "ru": "Медиаплеер (неактивен)"
    },
    "Middle Click (or Ctrl + Left)": {
        "zh_CN": "中键单击 (或 Ctrl + 左键)",
        "it": "Clic centrale (o Ctrl + Sinistro)",
        "es": "Clic central (o Ctrl + Izquierdo)",
        "fr": "Clic milieu (ou Ctrl + Gauche)",
        "ca": "Clic del mig (o Ctrl + Esquerre)",
        "de": "Mittelklick (oder Strg + Links)",
        "uk": "Клацання середньою кнопкою (або Ctrl + ліва)",
        "ru": "Средний щелчок (или Ctrl + левый)"
    },
    "Middle Click on MPRIS": {
        "zh_CN": "中键单击媒体播放器",
        "it": "Clic centrale su MPRIS",
        "es": "Clic central en MPRIS",
        "fr": "Clic milieu sur MPRIS",
        "ca": "Clic del mig a MPRIS",
        "de": "Mittelklick auf MPRIS",
        "uk": "Клацання середньою кнопкою на MPRIS",
        "ru": "Средний щелчок по MPRIS"
    },
    "Minimized": {
        "zh_CN": "已最小化",
        "it": "Ridotta a icona",
        "es": "Minimizada",
        "fr": "Minimisée",
        "ca": "Minimitzada",
        "de": "Minimiert",
        "uk": "Згорнуто",
        "ru": "Свёрнуто"
    },
    "Mouse Actions": {
        "zh_CN": "鼠标与手势操作",
        "it": "Azioni del mouse",
        "es": "Acciones del ratón",
        "fr": "Actions de la souris",
        "ca": "Accions del ratolí",
        "de": "Mausaktionen",
        "uk": "Дії миші",
        "ru": "Действия мыши"
    },
    "Mouse Scroll on App": {
        "zh_CN": "在应用图标上滚动鼠标滚轮",
        "it": "Rotellina del mouse sull'app",
        "es": "Rueda del ratón sobre la app",
        "fr": "Molette de la souris sur l'app",
        "ca": "Roda del ratolí sobre l'aplicació",
        "de": "Mausrad auf Anwendung",
        "uk": "Прокручування колеса на програмі",
        "ru": "Прокрутка колёсиком над приложением"
    },
    "Mouse Scroll on Brightness": {
        "zh_CN": "在亮度图标上滚动滚轮",
        "it": "Rotellina del mouse sulla luminosità",
        "es": "Rueda del ratón sobre el brillo",
        "fr": "Molette de la souris sur la luminosité",
        "ca": "Roda del ratolí sobre la brillantor",
        "de": "Mausrad auf Helligkeit",
        "uk": "Прокручування колеса на яскравості",
        "ru": "Прокрутка колёсиком над яркостью"
    },
    "Mouse Scroll on Dock Body": {
        "zh_CN": "在停靠栏空白底板上滚动滚轮",
        "it": "Rotellina del mouse sul corpo del dock",
        "es": "Rueda del ratón sobre el dock",
        "fr": "Molette de la souris sur le corps du dock",
        "ca": "Roda del ratolí sobre el cos del dock",
        "de": "Mausrad über dem Dock",
        "uk": "Прокручування колеса на тілі дока",
        "ru": "Прокрутка колёсиком над доком"
    },
    "Mouse Scroll on MPRIS": {
        "zh_CN": "在媒体播放器上滚动滚轮",
        "it": "Rotellina del mouse su MPRIS",
        "es": "Rueda del ratón sobre MPRIS",
        "fr": "Molette de la souris sur MPRIS",
        "ca": "Roda del ratolí a MPRIS",
        "de": "Mausrad auf MPRIS",
        "uk": "Прокручування колеса на MPRIS",
        "ru": "Прокрутка колёсиком над MPRIS"
    },
    "Mouse Scroll on Volume": {
        "zh_CN": "在音量图标上滚动滚轮",
        "it": "Rotellina del mouse sul volume",
        "es": "Rueda del ratón sobre el volumen",
        "fr": "Molette de la souris sur le volume",
        "ca": "Roda del ratolí sobre el volum",
        "de": "Mausrad auf Lautstärke",
        "uk": "Прокручування колеса на гучності",
        "ru": "Прокрутка колёсиком над громкостью"
    },
    "Network": {
        "zh_CN": "网络",
        "it": "Rete",
        "es": "Red",
        "fr": "Réseau",
        "ca": "Xarxa",
        "de": "Netzwerk",
        "uk": "Мережа",
        "ru": "Сеть"
    },
    "Network: Disconnected": {
        "zh_CN": "网络: 已断开",
        "it": "Rete: Disconnessa",
        "es": "Red: Desconectada",
        "fr": "Réseau : Déconnecté",
        "ca": "Xarxa: Desconnectada",
        "de": "Netzwerk: Getrennt",
        "uk": "Мережа: відключено",
        "ru": "Сеть: отключено"
    },
    "No Removable Devices": {
        "zh_CN": "无移动存储设备",
        "it": "Nessun dispositivo rimovibile",
        "es": "No hay dispositivos extraíbles",
        "fr": "Aucun périphérique amovible",
        "ca": "Cap dispositiu extraïble",
        "de": "Keine Wechseldatenträger",
        "uk": "Немає знімних пристроїв",
        "ru": "Нет съёмных устройств"
    },
    "No forecast data available": {
        "zh_CN": "暂无天气预报数据",
        "it": "Nessun dato di previsione disponibile",
        "es": "No hay datos de pronóstico disponibles",
        "fr": "Aucune donnée de prévision disponible",
        "ca": "No hi ha dades de previsió disponibles",
        "de": "Keine Vorhersagedaten verfügbar",
        "uk": "Немає даних прогнозу",
        "ru": "Нет данных прогноза"
    },
    "No internet connection": {
        "zh_CN": "无网络连接",
        "it": "Nessuna connessione Internet",
        "es": "Sin conexión a Internet",
        "fr": "Pas de connexion Internet",
        "ca": "Sense connexió a Internet",
        "de": "Keine Internetverbindung",
        "uk": "Немає з'єднання з інтернетом",
        "ru": "Нет подключения к интернету"
    },
    "No removable devices connected": {
        "zh_CN": "没有连接的可移动设备",
        "it": "Nessun dispositivo rimovibile connesso",
        "es": "No hay dispositivos extraíbles conectados",
        "fr": "Aucun périphérique amovible connecté",
        "ca": "No hi ha cap dispositiu extraïble connectat",
        "de": "Keine Wechseldatenträger verbunden",
        "uk": "Знімні пристрої не підключено",
        "ru": "Съёмные устройства не подключены"
    },
    "No valid WayPlank/Plank theme found in the selected file.\\nA valid theme must contain a 'dock.theme' configuration file.": {
        "zh_CN": "选定的文件中未找到有效的 WayPlank/Plank 主题。\\n有效主题必须包含 'dock.theme' 配置文件。",
        "it": "Nessun tema WayPlank/Plank valido trovato nel file selezionato.\\nUn tema valido deve contenere un file di configurazione 'dock.theme'.",
        "es": "No se encontró ningún tema válido de WayPlank/Plank en el archivo.\\nUn tema válido debe contener un archivo de configuración 'dock.theme'.",
        "fr": "Aucun thème WayPlank/Plank valide trouvé dans le fichier sélectionné.\\nUn thème valide doit contenir un fichier 'dock.theme'.",
        "ca": "No s'ha trobat cap tema de WayPlank/Plank vàlid al fitxer seleccionat.\\nUn tema vàlid ha de contenir un fitxer de configuració 'dock.theme'.",
        "de": "Kein gültiges WayPlank-/Plank-Theme in der ausgewählten Datei gefunden.\\nEin gültiges Theme muss eine Konfigurationsdatei 'dock.theme' enthalten.",
        "uk": "У вибраному файлі не знайдено дійсної теми WayPlank/Plank.\\nДійсна тема має містити файл конфігурації 'dock.theme'.",
        "ru": "В выбранном файле не найдено подходящей темы WayPlank/Plank.\nТема должна содержать файл конфигурации «dock.theme»."
    },
    "Notifications: Active": {
        "zh_CN": "通知: 正常接收",
        "it": "Notifiche: Attive",
        "es": "Notificaciones: Activas",
        "fr": "Notifications : Actives",
        "ca": "Notificacions: Actives",
        "de": "Benachrichtigungen: Aktiv",
        "uk": "Сповіщення: активні",
        "ru": "Уведомления: включены"
    },
    "Notifications: Silenced (Do Not Disturb)": {
        "zh_CN": "通知: 已静音 (请勿打扰模式)",
        "it": "Notifiche: Silenziate (Non disturbare)",
        "es": "Notificaciones: Silenciadas (No molestar)",
        "fr": "Notifications : Silencieuses (Ne pas déranger)",
        "ca": "Notificacions: Silenciades (No molesteu)",
        "de": "Benachrichtigungen: Stummgeschaltet (Nicht stören)",
        "uk": "Сповіщення: вимкнено («Не турбувати»)",
        "ru": "Уведомления: отключены (не беспокоить)"
    },
    "OK": {
        "zh_CN": "确定",
        "it": "OK",
        "es": "Aceptar",
        "fr": "OK",
        "ca": "D'acord",
        "de": "OK",
        "uk": "OK",
        "ru": "ОК"
    },
    "Offline": {
        "zh_CN": "离线",
        "it": "Non in linea",
        "es": "Desconectado",
        "fr": "Hors ligne",
        "ca": "Fora de línia",
        "de": "Offline",
        "uk": "Не в мережі",
        "ru": "Нет сети"
    },
    "One-shot sort in Free mode: [Plank] -> [Folders] -> [Docklets] -> [Apps] -> [Trash]": {
        "zh_CN": "自由模式下一键自动排序: [Plank] -> [文件夹] -> [插件] -> [应用] -> [回收站]",
        "it": "Ordinamento rapido in modalità libera: [Plank] -> [Cartelle] -> [Docklet] -> [App] -> [Cestino]",
        "es": "Ordenación con un clic en modo libre: [Plank] -> [Carpetas] -> [Docklets] -> [Apps] -> [Papelera]",
        "fr": "Tri rapide en mode libre : [Plank] -> [Dossiers] -> [Docklets] -> [Apps] -> [Corbeille]",
        "ca": "Ordenació d'un sol clic en mode lliure: [Plank] -> [Carpetes] -> [Docklets] -> [Aplicacions] -> [Paperera]",
        "de": "Einmaliges Sortieren im freien Modus: [Plank] -> [Ordner] -> [Docklets] -> [Apps] -> [Papierkorb]",
        "uk": "Одноразове сортування у вільному режимі: [Plank] -> [Теки] -> [Докліти] -> [Програми] -> [Смітник]",
        "ru": "Однократная сортировка в свободном режиме: [Plank] -> [Папки] -> [Доклеты] -> [Приложения] -> [Корзина]"
    },
    "Open": {
        "zh_CN": "打开",
        "it": "Apri",
        "es": "Abrir",
        "fr": "Ouvrir",
        "ca": "Obre",
        "de": "Öffnen",
        "uk": "Відкрити"
    },
    "Open Containing _Folder": {
        "zh_CN": "打开所在文件夹(_F)",
        "it": "Apri _cartella contenitrice",
        "es": "Abrir carpeta c_ontenedora",
        "fr": "Ouvrir le d_ossier parent",
        "ca": "Obre la carpeta c_ontenidora",
        "de": "Beinhaltenden _Ordner öffnen",
        "uk": "Відкрити _теку з файлом",
        "ru": "Открыть содержащую _папку"
    },
    "Open Developer Tools submenu (inspect launcher, config, theme)": {
        "zh_CN": "打开开发者工具子菜单 (检查启动器属性、配置目录及主题源码)",
        "it": "Apri sottomenu Strumenti di sviluppo (ispeziona lanciatore, config, tema)",
        "es": "Abrir submenú de Herramientas de desarrollo (inspeccionar lanzador, config, tema)",
        "fr": "Ouvrir le sous-menu Outils de développement (inspecter lanceur, config, thème)",
        "ca": "Obre el submenú d'eines de desenvolupament (inspecciona llançador, configuració, tema)",
        "de": "Untermenü „Entwicklerwerkzeuge“ öffnen (Starter, Konfiguration und Theme untersuchen)",
        "uk": "Відкрити підменю засобів розробника (перевірка запускача, конфігурації, теми)",
        "ru": "Открытие подменю «Инструменты разработчика» (значок запуска, конфигурация, тема)"
    },
    "Open Screenshots Folder": {
        "zh_CN": "打开截屏保存目录",
        "it": "Apri cartella schermate",
        "es": "Abrir carpeta de capturas",
        "fr": "Ouvrir le dossier des captures",
        "ca": "Obre la carpeta de captures",
        "de": "Ordner für Bildschirmfotos öffnen",
        "uk": "Відкрити теку знімків екрана",
        "ru": "Открыть папку снимков экрана"
    },
    "Open config folder": {
        "zh_CN": "打开配置目录",
        "it": "Apri cartella di configurazione",
        "es": "Abrir carpeta de configuración",
        "fr": "Ouvrir le dossier de configuration",
        "ca": "Obre la carpeta de configuració",
        "de": "Konfigurationsordner öffnen",
        "uk": "Відкрити теку конфігурації",
        "ru": "Открыть папку конфигурации"
    },
    "Open context menu (Recent Documents, Quicklists, Keep in Dock, Change Icon, Shortcuts & Gestures, Preferences)": {
        "zh_CN": "打开右键菜单 (最近打开文档、快捷操作列表、固定至 Dock、更改图标、快捷键与手势、首选项)",
        "it": "Apri menu contestuale (Documenti recenti, Quicklist, Mantieni nel dock, Cambia icona, Scorciatoie e gesti, Preferenze)",
        "es": "Abrir menú contextual (Documentos recientes, Listas rápidas, Mantener en dock, Cambiar icono, Atajos y gestos, Preferencias)",
        "fr": "Ouvrir le menu contextuel (Documents récents, Listes rapides, Garder dans le dock, Changer d'icône, Raccourcis et gestes, Préférences)",
        "ca": "Obre el menú contextual (Documents recents, Llistes ràpides, Mantén al dock, Canvia la icona, Dreceres i gestos, Preferències)",
        "de": "Kontextmenü öffnen (Zuletzt verwendete Dokumente, Schnelllisten, Im Dock behalten, Symbol ändern, Tastenkürzel &amp; Gesten, Einstellungen)",
        "uk": "Відкрити контекстне меню (Нещодавні документи, Швидкі списки, Залишити в доку, Змінити піктограму, Скорочення та жести, Параметри)",
        "ru": "Открытие контекстного меню (недавние документы, быстрые списки, «Оставить в доке», «Сменить значок», «Сочетания клавиш и жесты», «Параметры»)"
    },
    "Open current theme file": {
        "zh_CN": "打开当前主题文件",
        "it": "Apri file del tema corrente",
        "es": "Abrir archivo del tema actual",
        "fr": "Ouvrir le fichier du thème actuel",
        "ca": "Obre el fitxer del tema actual",
        "de": "Aktuelle Theme-Datei öffnen",
        "uk": "Відкрити файл поточної теми",
        "ru": "Открыть файл текущей темы"
    },
    "Open dark-themed categorized smart application menu": {
        "zh_CN": "打开深色高质感分类智能应用抽屉",
        "it": "Apri menu applicazioni intelligente categorizzato con tema scuro",
        "es": "Abrir menú inteligente de aplicaciones categorizado con tema oscuro",
        "fr": "Ouvrir le menu intelligent des applications classées par catégorie avec thème sombre",
        "ca": "Obre el menú d'aplicacions categoritzat amb tema fosc",
        "de": "Kategorisiertes Anwendungsmenü im Dunkelmodus öffnen",
        "uk": "Відкрити темне розумне меню програм із категоріями",
        "ru": "Открытие тёмного умного меню приложений по категориям"
    },
    "Open dock preferences menu directly, even over an icon": {
        "zh_CN": "直接呼出停靠栏首选项菜单 (即使鼠标位于图标上方)",
        "it": "Apri direttamente il menu delle preferenze del dock, anche sopra un'icona",
        "es": "Abrir directamente el menú de preferencias del dock, incluso sobre un icono",
        "fr": "Ouvrir directement les préférences du dock, même sur une icône",
        "ca": "Obre directament el menú de preferències del dock, fins i tot sobre una icona",
        "de": "Dock-Einstellungsmenü direkt öffnen, auch über einem Symbol",
        "uk": "Відкрити меню параметрів дока безпосередньо, навіть над піктограмою",
        "ru": "Открытие меню параметров дока напрямую, даже над значком"
    },
    "Open dock preferences menu from any empty dock area or separator": {
        "zh_CN": "从停靠栏任意空白区域或分隔线上打开首选项设置",
        "it": "Apri il menu delle preferenze da qualsiasi area vuota o separatore del dock",
        "es": "Abrir el menú de preferencias desde cualquier área vacía o separador",
        "fr": "Ouvrir les préférences du dock depuis un espace vide ou un séparateur",
        "ca": "Obre el menú de preferències del dock des de qualsevol àrea buida o separador",
        "de": "Dock-Einstellungsmenü von einem freien Bereich oder Trenner aus öffnen",
        "uk": "Відкрити меню параметрів дока з будь-якої порожньої ділянки дока або роздільника",
        "ru": "Открытие меню параметров дока из любой пустой области или разделителя"
    },
    "Open dockitem file": {
        "zh_CN": "打开 dockitem 文件",
        "it": "Apri file dockitem",
        "es": "Abrir archivo dockitem",
        "fr": "Ouvrir le fichier dockitem",
        "ca": "Obre el fitxer dockitem",
        "de": "Dockitem-Datei öffnen",
        "uk": "Відкрити файл dockitem",
        "ru": "Открыть файл dockitem"
    },
    "Open launcher file": {
        "zh_CN": "打开启动器 .desktop 文件",
        "it": "Apri file del lanciatore",
        "es": "Abrir archivo del lanzador",
        "fr": "Ouvrir le fichier du lanceur",
        "ca": "Obre el fitxer del llançador",
        "de": "Starterdatei öffnen",
        "uk": "Відкрити файл запускача",
        "ru": "Открыть файл значка запуска"
    },
    "Open the dropped file directly with that application": {
        "zh_CN": "直接使用该应用程序打开拖放的文件",
        "it": "Apri il file rilasciato direttamente con quell'applicazione",
        "es": "Abrir el archivo soltado directamente con esa aplicación",
        "fr": "Ouvrir le fichier déposé directement avec cette application",
        "ca": "Obre el fitxer arrossegat directament amb aquesta aplicació",
        "de": "Die abgelegte Datei direkt mit dieser Anwendung öffnen",
        "uk": "Відкрити скинутий файл безпосередньо в цій програмі",
        "ru": "Открытие брошенного файла прямо в этом приложении"
    },
    "Open this interactive guide directly from any item context menu": {
        "zh_CN": "从任意图标右键菜单中快速打开此交互式指南",
        "it": "Apri questa guida interattiva direttamente dal menu contestuale di qualsiasi elemento",
        "es": "Abrir esta guía interactiva directamente desde el menú contextual de cualquier elemento",
        "fr": "Ouvrir ce guide interactif depuis le menu contextuel de n'importe quel élément",
        "ca": "Obre aquesta guia interactiva directament des de qualsevol menú contextual",
        "de": "Diesen interaktiven Leitfaden direkt aus dem Kontextmenü öffnen",
        "uk": "Відкрити цей інтерактивний посібник із контекстного меню будь-якого елемента",
        "ru": "Открытие этого интерактивного руководства прямо из контекстного меню любого элемента"
    },
    "Organizing, pinning, reordering and interacting with dock items": {
        "zh_CN": "停靠栏图标的整理、固定、重排及深度交互",
        "it": "Organizzazione, blocco, riordino e interazione con gli elementi del dock",
        "es": "Organización, fijación, reordenación e interacción con elementos del dock",
        "fr": "Organisation, épinglage, réorganisation et interaction avec les éléments du dock",
        "ca": "Organització, ancoratge, reordenació i interacció amb els elements del dock",
        "de": "Organisieren, Anheften, Neuordnen und Interagieren mit Dock-Elementen",
        "uk": "Упорядкування, закріплення, переміщення елементів дока та взаємодія з ними",
        "ru": "Упорядочивание, закрепление, перемещение элементов дока и работа с ними"
    },
    "Overcast": {
        "zh_CN": "阴天",
        "it": "Coperto",
        "es": "Nublado",
        "fr": "Couvert",
        "ca": "Encobert",
        "de": "Bedeckt",
        "uk": "Похмуро",
        "ru": "Пасмурно"
    },
    "P_revious Track": {
        "zh_CN": "上一曲(_R)",
        "it": "Traccia p_recedente",
        "es": "Pista a_nterior",
        "fr": "Piste p_récédente",
        "ca": "Pista a_nterior",
        "de": "_Vorheriger Titel",
        "uk": "_Попередня доріжка",
        "ru": "_Предыдущий трек"
    },
    "Partially supported compositors: %s": {
        "zh_CN": "部分支持的混成器: %s",
        "it": "Compositori parzialmente supportati: %s",
        "es": "Compositores parcialmente compatibles: %s",
        "fr": "Compositeurs partiellement pris en charge : %s",
        "ca": "Compositors parcialment compatibles: %s",
        "de": "Teilweise unterstützte Compositoren: %s",
        "uk": "Частково підтримувані композитори: %s",
        "ru": "Частично поддерживаемые композиторы: %s"
    },
    "Partially supported compositors: none": {
        "zh_CN": "部分支持的混成器: 无",
        "it": "Compositori parzialmente supportati: nessuno",
        "es": "Compositores parcialmente compatibles: ninguno",
        "fr": "Compositeurs partiellement pris en charge : aucun",
        "ca": "Compositors parcialment compatibles: cap",
        "de": "Teilweise unterstützte Compositoren: keine",
        "uk": "Частково підтримувані композитори: немає",
        "ru": "Частично поддерживаемые композиторы: нет"
    },
    "Partly cloudy": {
        "zh_CN": "多云",
        "it": "Parzialmente nuvoloso",
        "es": "Parcialmente nublado",
        "fr": "Partiellement nuageux",
        "ca": "Parcialment ennuvolat",
        "de": "Teilweise bewölkt",
        "uk": "Мінлива хмарність",
        "ru": "Переменная облачность"
    },
    "Pin a new application or folder drawer to the dock": {
        "zh_CN": "固定新的应用程序或文件夹抽屉至停靠栏",
        "it": "Fissa una nuova applicazione o cassetto cartelle nel dock",
        "es": "Fija una nueva aplicación o cajón de carpetas en el dock",
        "fr": "Épingler une nouvelle application ou un tiroir de dossiers au dock",
        "ca": "Ancora una aplicació o calaix de carpetes al dock",
        "de": "Eine neue Anwendung oder einen Ordner am Dock anheften",
        "uk": "Закріпити в доку нову програму або шухляду-теку",
        "ru": "Закрепление в доке нового приложения или выдвижной папки"
    },
    "Play / _Pause": {
        "zh_CN": "播放 / 暂停(_P)",
        "it": "Riproduci / _Pausa",
        "es": "Reproducir / _Pausa",
        "fr": "Lecture / _Pause",
        "ca": "Reprodueix / _Pausa",
        "de": "Wiedergabe / _Pause",
        "uk": "Відтворити / _Пауза",
        "ru": "Воспроизведение / _пауза"
    },
    "Play or pause media playback": {
        "zh_CN": "播放或暂停多媒体播放",
        "it": "Riproduci o metti in pausa la riproduzione multimediale",
        "es": "Reproducir o pausar la reproducción de medios",
        "fr": "Lire ou mettre en pause la lecture multimédia",
        "ca": "Reprodueix o posa en pausa la reproducció",
        "de": "Medienwiedergabe starten oder pausieren",
        "uk": "Відтворити або призупинити відтворення медіа",
        "ru": "Воспроизведение или пауза"
    },
    "Please verify internet connection or location in Settings.": {
        "zh_CN": "请在设置中检查网络连接或城市位置是否正确。",
        "it": "Verifica la connessione a Internet o la posizione nelle Impostazioni.",
        "es": "Compruebe la conexión a Internet o la ubicación en Ajustes.",
        "fr": "Veuillez vérifier la connexion Internet ou l'emplacement dans les Paramètres.",
        "ca": "Comproveu la connexió a Internet o la ubicació a la configuració.",
        "de": "Bitte überprüfen Sie die Internetverbindung oder den Standort in den Einstellungen.",
        "uk": "Перевірте з'єднання з інтернетом або місцезнаходження в параметрах.",
        "ru": "Проверьте подключение к интернету или местоположение в параметрах."
    },
    "Power off the computer": {
        "zh_CN": "彻底关闭计算机电源",
        "it": "Spegni il computer",
        "es": "Apagar el ordenador",
        "fr": "Éteindre l'ordinateur",
        "ca": "Apaga l'ordinador",
        "de": "Computer ausschalten",
        "uk": "Вимкнути живлення комп'ютера",
        "ru": "Выключить компьютер"
    },
    "Preferences": {
        "zh_CN": "首选项",
        "it": "Preferenze",
        "es": "Preferencias",
        "fr": "Préférences",
        "ca": "Preferències",
        "de": "Einstellungen",
        "uk": "Параметри",
        "ru": "Параметры"
    },
    "Preferences & System Menu:": {
        "zh_CN": "偏好设置与系统菜单：",
        "it": "Preferenze e Menu di Sistema:",
        "es": "Preferencias y Menú del Sistema:",
        "fr": "Préférences et Menu Système :",
        "ca": "Preferències i Menú del Sistema:",
        "de": "Einstellungen und Systemmenü:",
        "uk": "Параметри та системне меню:",
        "ru": "Параметры и системное меню:"
    },
    "Preferences -> Theme Manager": {
        "zh_CN": "首选项 -> 主题管理器",
        "it": "Preferenze -> Gestore temi",
        "es": "Preferencias -> Gestor de temas",
        "fr": "Préférences -> Gestionnaire de thèmes",
        "ca": "Preferències -> Gestor de temes",
        "de": "Einstellungen -> Theme-Manager",
        "uk": "Параметри -> Менеджер тем",
        "ru": "Параметры -> Менеджер тем"
    },
    "Preferences Icon (Accordion)": {
        "zh_CN": "首选项图标 (折叠风琴)",
        "it": "Icona preferenze (Fisarmonica)",
        "es": "Icono de preferencias (Acordeón)",
        "fr": "Icône des préférences (Accordéon)",
        "ca": "Icona de preferències (Acordió)",
        "de": "Einstellungssymbol (Akkordeon)",
        "uk": "Піктограма параметрів (акордеон)",
        "ru": "Значок параметров (выдвижная панель)"
    },
    "Preferences...": {
        "zh_CN": "首选项...",
        "it": "Preferenze...",
        "es": "Preferencias...",
        "fr": "Préférences...",
        "ca": "Preferències...",
        "de": "Einstellungen...",
        "uk": "Параметри..."
    },
    "Print info to stdout": {
        "zh_CN": "打印信息至控制台",
        "it": "Stampa info su stdout",
        "es": "Imprimir información en stdout",
        "fr": "Afficher les infos sur stdout",
        "ca": "Imprimeix informació a stdout",
        "de": "Informationen auf stdout ausgeben",
        "uk": "Вивести інформацію в stdout",
        "ru": "Вывести сведения в stdout"
    },
    "Put computer into low-power sleep mode": {
        "zh_CN": "将计算机置于低功耗睡眠待机状态",
        "it": "Metti il computer in modalità di sospensione a basso consumo",
        "es": "Poner el ordenador en modo de suspensión de bajo consumo",
        "fr": "Mettre l'ordinateur en mode veille basse consommation",
        "ca": "Posa l'ordinador en mode de baix consum",
        "de": "Computer in den Energiesparmodus versetzen",
        "uk": "Перевести комп'ютер у режим сну з низьким енергоспоживанням",
        "ru": "Перевести компьютер в энергосберегающий режим сна"
    },
    "Quit": {
        "zh_CN": "退出",
        "it": "Esci",
        "es": "Salir",
        "fr": "Quitter",
        "ca": "Surt",
        "de": "Beenden",
        "uk": "Завершити"
    },
    "Quit WayPlank": {
        "zh_CN": "退出 WayPlank",
        "it": "Esci da WayPlank",
        "es": "Salir de WayPlank",
        "fr": "Quitter WayPlank",
        "ca": "Surt de WayPlank",
        "de": "WayPlank beenden",
        "uk": "Завершити WayPlank"
    },
    "Rain": {
        "zh_CN": "降雨",
        "it": "Pioggia",
        "es": "Lluvia",
        "fr": "Pluie",
        "ca": "Pluja",
        "de": "Regen",
        "uk": "Дощ",
        "ru": "Дождь"
    },
    "Rain showers": {
        "zh_CN": "阵雨",
        "it": "Rovesci di pioggia",
        "es": "Chubascos",
        "fr": "Averses de pluie",
        "ca": "Ruixats",
        "de": "Regenschauer",
        "uk": "Короткочасні дощі",
        "ru": "Ливень"
    },
    "Real-time automatic Light/Dark mode switching on KDE and GNOME": {
        "zh_CN": "深度联动 KDE Plasma 与 GNOME 实时自动跟随系统明暗深浅模式",
        "it": "Passaggio automatico in tempo reale tra modalità Chiara e Scura su KDE e GNOME",
        "es": "Cambio automático en tiempo real entre modo Claro y Oscuro en KDE y GNOME",
        "fr": "Basculement automatique en temps réel entre mode Clair et Sombre sur KDE et GNOME",
        "ca": "Canvi automàtic en temps real de mode clar/fosc a KDE i GNOME",
        "de": "Automatischer Echtzeit-Wechsel zwischen Hell- und Dunkelmodus unter KDE und GNOME",
        "uk": "Автоматичне перемикання світлого/темного режиму в реальному часі в KDE та GNOME",
        "ru": "Автоматическое переключение светлого/тёмного режима в реальном времени в KDE и GNOME"
    },
    "Reboot the operating system": {
        "zh_CN": "重启操作系统",
        "it": "Riavvia il sistema operativo",
        "es": "Reiniciar el sistema operativo",
        "fr": "Redémarrer le système d'exploitation",
        "ca": "Reinicia el sistema operatiu",
        "de": "Betriebssystem neu starten",
        "uk": "Перезавантажити операційну систему",
        "ru": "Перезагрузить операционную систему"
    },
    "Recent Files": {
        "zh_CN": "最近打开的文件",
        "it": "File recenti",
        "es": "Archivos recientes",
        "fr": "Fichiers récents",
        "ca": "Fitxers recents",
        "de": "Zuletzt verwendete Dateien",
        "uk": "Нещодавні файли",
        "ru": "Недавние файлы"
    },
    "Reserve Screen Space:": {
        "zh_CN": "保留屏幕空间:",
        "it": "Riserva spazio su schermo:",
        "es": "Reservar espacio en pantalla:",
        "fr": "Réserver l'espace à l'écran :",
        "ca": "Reserva espai a la pantalla:",
        "de": "Bildschirmplatz reservieren:",
        "uk": "Зарезервувати екранний простір:",
        "ru": "Резервировать место на экране:"
    },
    "Reserve screen space matching the dock thickness (Panel Mode) so maximized windows tile without overlapping the dock; requires Hide Dock and Icon Zoom to be disabled (automatically turns off if either is enabled)": {
        "zh_CN": "根据 Dock 厚度保留屏幕空间(面板模式)，使最大化窗口贴边平铺而不覆盖 Dock；需要同时禁用“隐藏 Dock”与“图标缩放”(若启用其中之一将自动关闭)",
        "it": "Riserva spazio a schermo pari allo spessore della dock (Modalità Pannello) per affiancare le finestre massimizzate senza sovrapporle; richiede che 'Nascondi dock' e 'Ingrandimento icone' siano disattivati (si disattiva automaticamente se uno dei due viene abilitato)",
        "es": "Reserva espacio en pantalla según el grosor del dock (Modo Panel) para que las ventanas maximizadas no se superpongan; requiere desactivar 'Ocultar dock' y 'Zoom de iconos' (se desactiva automáticamente si se activa alguno)",
        "fr": "Réserve l'espace à l'écran selon l'épaisseur du dock (Mode Panneau) afin que les fenêtres maximisées ne le chevauchent pas ; nécessite de désactiver 'Masquer le dock' et 'Zoom des icônes' (se désactive automatiquement si l'un est activé)",
        "ca": "Reserva espai a la pantalla segons el gruix del dock (Mode Tauler) perquè les finestres maximitzades no el superposin; requereix desactivar 'Amaga el dock' i 'Zoom de les icones' (es desactiva automàticament si s'activa algun)",
        "de": "Reserviert Bildschirmplatz entsprechend der Dock-Dicke (Panel-Modus), sodass maximierte Fenster das Dock nicht überlappen; erfordert deaktiviertes 'Dock ausblenden' und 'Symbol-Vergrößerung' (wird automatisch deaktiviert, wenn eines davon aktiviert wird)",
        "uk": "Резервує екранний простір відповідно до товщини дока (режим панелі), щоб максимізовані вікна не перекривали його; вимагає вимкнення 'Приховувати док' та 'Збільшення значків' (автоматично вимикається, якщо будь-яке з них увімкнено)"
    },
    "Refresh Weather": {
        "zh_CN": "刷新天气",
        "it": "Aggiorna meteo",
        "es": "Actualizar tiempo",
        "fr": "Actualiser la météo",
        "ca": "Actualitza el temps",
        "de": "Wetter aktualisieren",
        "uk": "Оновити погоду",
        "ru": "Обновить погоду"
    },
    "Removable Drives": {
        "zh_CN": "可移动驱动器",
        "it": "Unità rimovibili",
        "es": "Unidades extraíbles",
        "fr": "Lecteurs amovibles",
        "ca": "Unitats extraïbles",
        "de": "Wechseldatenträger",
        "uk": "Знімні диски",
        "ru": "Съёмные накопители"
    },
    "Removable Drives (%u mounted)": {
        "zh_CN": "可移动驱动器 (%u 个已挂载)",
        "it": "Unità rimovibili (%u montate)",
        "es": "Unidades extraíbles (%u montadas)",
        "fr": "Lecteurs amovibles (%u montés)",
        "ca": "Unitats extraïbles (%u muntades)",
        "de": "Wechseldatenträger (%u eingehängt)",
        "uk": "Знімні диски (змонтовано: %u)",
        "ru": "Съёмные накопители (смонтировано: %u)"
    },
    "Removable Drives (None connected)": {
        "zh_CN": "可移动驱动器 (未连接)",
        "it": "Unità rimovibili (Nessuna connessa)",
        "es": "Unidades extraíbles (Ninguna conectada)",
        "fr": "Lecteurs amovibles (Aucun connecté)",
        "ca": "Unitats extraïbles (cap connectada)",
        "de": "Wechseldatenträger (Keine angeschlossen)",
        "uk": "Знімні диски (жодного не підключено)",
        "ru": "Съёмные накопители (не подключены)"
    },
    "Reorder strictly within category bounds; Preferences anchor stays locked": {
        "zh_CN": "严格在所属分类界限内重排；首选项锚点始终保持锁定",
        "it": "Riordina rigorosamente entro i confini della categoria; le Preferenze restano bloccate",
        "es": "Reordena dentro de los límites de categoría; el ancla de Preferencias permanece fija",
        "fr": "Réorganisation strictement par catégorie ; l'ancre des Préférences reste verrouillée",
        "ca": "Reordena estrictament dins dels límits de cada categoria; l'ancoratge de preferències roman bloquejat",
        "de": "Nur innerhalb der Kategoriegrenzen neu anordnen; Einstellungen bleiben fixiert",
        "uk": "Переупорядковувати лише в межах категорії; якір параметрів залишається заблокованим",
        "ru": "Перемещение строго в пределах категории; значок параметров остаётся закреплённым"
    },
    "Report a _Bug Online...": {
        "zh_CN": "在线报告问题(_B)...",
        "it": "Segnala un _bug online...",
        "es": "Informar de un _error en línea...",
        "fr": "Signaler une _anomalie en ligne...",
        "ca": "Informa d'un _error en línia...",
        "de": "_Fehler online melden...",
        "uk": "Повідомити про _помилку в мережі...",
        "ru": "Сообщить об _ошибке..."
    },
    "Requires touching the physical screen edge (1px) to reveal the dock, preventing accidental triggers; when disabled, reveals 10px before the edge for fluid unhiding": {
        "zh_CN": "需触及屏幕物理最边缘 (1px) 方可呼出停靠栏以防误触；关闭后则在边缘 10px 范围内平滑灵敏呼出",
        "it": "Richiede di toccare il bordo fisico dello schermo (1px) per mostrare il dock, evitando aperture accidentali; se disabilitato, mostra 10px prima per una comparsa fluida",
        "es": "Requiere tocar el borde físico de la pantalla (1px) para mostrar el dock, evitando aperturas accidentales; deshabilitado muestra 10px antes",
        "fr": "Nécessite de toucher le bord de l'écran (1px) pour afficher le dock ; désactivé, réapparaît à 10px pour plus de fluidité",
        "ca": "Requereix tocar la vora física de la pantalla (1px) per mostrar el dock, evitant activacions accidentals; quan està desactivat, es mostra 10px abans de la vora per a una aparició fluida",
        "de": "Erfordert das Berühren des Bildschirmrands (1 px), um das Dock anzuzeigen und versehentliche Auslöser zu vermeiden; deaktiviert erscheint das Dock bereits 10 px vor dem Rand",
        "uk": "Вимагає торкання фізичного краю екрана (1 пікс.) для показу дока, що запобігає випадковому спрацюванню; якщо вимкнено, док з'являється за 10 пікс. до краю для плавного показу",
        "ru": "Для появления дока нужно коснуться физического края экрана (1 пикс.), что предотвращает случайные срабатывания; если отключено, док появляется за 10 пикс. до края для плавного показа"
    },
    "Restart": {
        "zh_CN": "重启",
        "it": "Riavvia",
        "es": "Reiniciar",
        "fr": "Redémarrer",
        "ca": "Reinicia",
        "de": "Neustart",
        "uk": "Перезавантажити",
        "ru": "Перезагрузить"
    },
    "Restart System": {
        "zh_CN": "重启系统",
        "it": "Riavvia sistema",
        "es": "Reiniciar sistema",
        "fr": "Redémarrer le système",
        "ca": "Reinicia el sistema",
        "de": "System neu starten",
        "uk": "Перезавантажити систему",
        "ru": "Перезагрузка системы"
    },
    "Restart System?": {
        "zh_CN": "重启计算机系统？",
        "it": "Riavviare il sistema?",
        "es": "¿Reiniciar sistema?",
        "fr": "Redémarrer le système ?",
        "ca": "Voleu reiniciar el sistema?",
        "de": "System neu starten?",
        "uk": "Перезавантажити систему?",
        "ru": "Перезагрузить систему?"
    },
    "Restore Default": {
        "zh_CN": "恢复默认",
        "it": "Ripristina predefinito",
        "es": "Restaurar predeterminado",
        "fr": "Restaurer par défaut",
        "ca": "Restaura per defecte",
        "de": "Standard wiederherstellen",
        "uk": "Відновити типове",
        "ru": "Восстановить по умолчанию"
    },
    "Resume Notifications": {
        "zh_CN": "恢复接收通知",
        "it": "Riattiva notifiche",
        "es": "Reanudar notificaciones",
        "fr": "Réactiver les notifications",
        "ca": "Reprn les notificacions",
        "de": "Benachrichtigungen fortsetzen",
        "uk": "Увімкнути сповіщення",
        "ru": "Возобновить уведомления"
    },
    "Revert to the original default icon": {
        "zh_CN": "恢复原始默认图标",
        "it": "Ripristina l'icona predefinita originale",
        "es": "Volver al icono predeterminado original",
        "fr": "Revenir à l'icône par défaut d'origine",
        "ca": "Restaura la icona predeterminada original",
        "de": "Zum ursprünglichen Standardsymbol zurückkehren",
        "uk": "Повернутися до початкової піктограми за замовчуванням",
        "ru": "Вернуть исходный значок по умолчанию"
    },
    "Right Click -> Change Icon...": {
        "zh_CN": "右键单击 -> 更改图标...",
        "it": "Clic destro -> Cambia icona...",
        "es": "Clic derecho -> Cambiar icono...",
        "fr": "Clic droit -> Changer d'icône...",
        "ca": "Clic dret -> Canvia la icona...",
        "de": "Rechtsklick -> Symbol ändern...",
        "uk": "Клацання правою кнопкою -> Змінити піктограму...",
        "ru": "Правый щелчок -> Сменить значок..."
    },
    "Right Click -> Shortcuts & Gestures": {
        "zh_CN": "右键单击 -> 快捷键与手势",
        "it": "Clic destro -> Scorciatoie e gesti",
        "es": "Clic derecho -> Atajos y gestos",
        "fr": "Clic droit -> Raccourcis et gestes",
        "ca": "Clic dret -> Dreceres i gestos",
        "de": "Rechtsklick -> Tastenkürzel & Gesten",
        "uk": "Клацання правою кнопкою -> Скорочення та жести",
        "ru": "Правый щелчок -> Сочетания клавиш и жесты"
    },
    "Right Click on Any Item": {
        "zh_CN": "在任何项目上右键单击",
        "it": "Clic destro su qualsiasi elemento",
        "es": "Clic derecho en cualquier elemento",
        "fr": "Clic droit sur n'importe quel élément",
        "ca": "Clic dret sobre qualsevol element",
        "de": "Rechtsklick auf ein beliebiges Element",
        "uk": "Клацання правою кнопкою на будь-якому елементі",
        "ru": "Правый щелчок по любому элементу"
    },
    "Right Click on space / separator": {
        "zh_CN": "在底板空白处或分隔线上右键单击",
        "it": "Clic destro su spazio vuoto / separatore",
        "es": "Clic derecho en espacio / separador",
        "fr": "Clic droit sur un espace / séparateur",
        "ca": "Clic dret a l'espai buit o separador",
        "de": "Rechtsklick auf freien Bereich / Trenner",
        "uk": "Клацання правою кнопкою на проміжку / роздільнику",
        "ru": "Правый щелчок по пустому месту / разделителю"
    },
    "Running": {
        "zh_CN": "运行中",
        "it": "In esecuzione",
        "es": "En ejecución",
        "fr": "En cours d'exécution",
        "ca": "En execució",
        "de": "Aktiv",
        "uk": "Запущено",
        "ru": "Запущено"
    },
    "Safe to Remove": {
        "zh_CN": "可安全移除",
        "it": "Sicuro da rimuovere",
        "es": "Seguro para retirar",
        "fr": "Peut être retiré en toute sécurité",
        "ca": "Segur d'extreure",
        "de": "Sicher zu entfernen",
        "uk": "Можна безпечно відключити",
        "ru": "Можно извлечь"
    },
    "Save & Apply": {
        "zh_CN": "保存并应用",
        "it": "Salva e applica",
        "es": "Guardar y aplicar",
        "fr": "Enregistrer et appliquer",
        "ca": "Desa i aplica",
        "de": "Speichern & Anwenden",
        "uk": "Зберегти й застосувати",
        "ru": "Сохранить и применить"
    },
    "Screen Brightness": {
        "zh_CN": "屏幕亮度",
        "it": "Luminosità schermo",
        "es": "Brillo de pantalla",
        "fr": "Luminosité de l'écran",
        "ca": "Brillantor de la pantalla",
        "de": "Bildschirmhelligkeit",
        "uk": "Яскравість екрана",
        "ru": "Яркость экрана"
    },
    "Screen Brightness: %d%%": {
        "zh_CN": "屏幕亮度: %d%%",
        "it": "Luminosità schermo: %d%%",
        "es": "Brillo de pantalla: %d%%",
        "fr": "Luminosité de l'écran : %d%%",
        "ca": "Brillantor de la pantalla: %d%%",
        "de": "Bildschirmhelligkeit: %d%%",
        "uk": "Яскравість екрана: %d%%",
        "ru": "Яркость экрана: %d%%"
    },
    "Screenshot": {
        "zh_CN": "截屏",
        "it": "Schermata",
        "es": "Captura de pantalla",
        "fr": "Capture d'écran",
        "ca": "Captura de pantalla",
        "de": "Bildschirmfoto",
        "uk": "Знімок екрана",
        "ru": "Снимок экрана"
    },
    "Scroll on Overflow active: %dpx preserved": {
        "zh_CN": "超限平滑翻页已激活: 保留图标大小 %dpx",
        "it": "Scorrimento per overflow attivo: %dpx preservati",
        "es": "Desplazamiento por desbordamiento activo: %dpx preservados",
        "fr": "Défilement actif : %dpx préservés",
        "ca": "Desplaçament per desbordament actiu: %dpx conservats",
        "de": "Überlauf-Scrollen aktiv: %dpx beibehalten",
        "uk": "Прокручування при переповненні активне: збережено %d пікс.",
        "ru": "Прокрутка при переполнении включена: сохраняется %d пикс."
    },
    "Search theme icons (e.g. browser, folder, games, edit)...": {
        "zh_CN": "搜索主题图标库 (例如: browser, folder, games, edit)...",
        "it": "Cerca icone del tema (es. browser, cartella, giochi, modifica)...",
        "es": "Buscar iconos del tema (ej. navegador, carpeta, juegos, edición)...",
        "fr": "Rechercher des icônes de thème (ex. navigateur, dossier, jeux, édition)...",
        "ca": "Cerca icones del tema (p. ex. navegador, carpeta, jocs, edició)...",
        "de": "Theme-Symbole suchen (z. B. Browser, Ordner, Spiele, Bearbeiten)...",
        "uk": "Пошук піктограм теми (напр. браузер, тека, ігри, редагування)...",
        "ru": "Поиск значков темы (например: browser, folder, games, edit)..."
    },
    "Select": {
        "zh_CN": "选择",
        "it": "Seleziona",
        "es": "Seleccionar",
        "fr": "Sélectionner",
        "ca": "Selecciona",
        "de": "Auswählen",
        "uk": "Вибрати",
        "ru": "Выбрать"
    },
    "Select Icon File": {
        "zh_CN": "选择图标文件",
        "it": "Seleziona file icona",
        "es": "Seleccionar archivo de icono",
        "fr": "Sélectionner un fichier d'icône",
        "ca": "Selecciona el fitxer d'icona",
        "de": "Symboldatei auswählen",
        "uk": "Виберіть файл піктограми",
        "ru": "Выбор файла значка"
    },
    "Select icon for: ": {
        "zh_CN": "选择图标: ",
        "it": "Seleziona icona per: ",
        "es": "Seleccionar icono para: ",
        "fr": "Sélectionner une icône pour : ",
        "ca": "Selecciona la icona per a: ",
        "de": "Symbol auswählen für: ",
        "uk": "Виберіть піктограму для: ",
        "ru": "Выберите значок для: "
    },
    "Session": {
        "zh_CN": "电源与会话",
        "it": "Sessione",
        "es": "Sesión",
        "fr": "Session",
        "ca": "Sessió",
        "de": "Sitzung",
        "uk": "Сеанс"
    },
    "Session & Power": {
        "zh_CN": "电源与会话",
        "it": "Sessione e alimentazione",
        "es": "Sesión y energía",
        "fr": "Session et alimentation",
        "ca": "Sessió i energia",
        "de": "Sitzung & Energie",
        "uk": "Сеанс і живлення",
        "ru": "Сеанс и питание"
    },
    "Session &amp; Power": {
        "zh_CN": "电源与会话",
        "it": "Sessione e alimentazione",
        "es": "Sesión y energía",
        "fr": "Session et alimentation",
        "ca": "Sessió i energia",
        "de": "Sitzung &amp; Energie",
        "uk": "Сеанс і живлення",
        "ru": "Сеанс и питание"
    },
    "Session / Power": {
        "zh_CN": "电源与会话",
        "it": "Sessione / Alimentazione",
        "es": "Sesión / Energía",
        "fr": "Session / Alimentation",
        "ca": "Sessió / Energia",
        "de": "Sitzung / Energie",
        "uk": "Сеанс / Живлення",
        "ru": "Сеанс / питание"
    },
    "Session _Dialog...": {
        "zh_CN": "会话管理窗口(_D)...",
        "it": "_Finestra di sessione...",
        "es": "_Diálogo de sesión...",
        "fr": "_Dialogue de session...",
        "ca": "_Diàleg de sessió...",
        "de": "_Sitzungsdialog...",
        "uk": "_Діалог сеансу...",
        "ru": "_Диалог сеанса..."
    },
    "Set Location...": {
        "zh_CN": "设置城市位置...",
        "it": "Imposta posizione...",
        "es": "Establecer ubicación...",
        "fr": "Définir l'emplacement...",
        "ca": "Defineix la ubicació...",
        "de": "Standort festlegen...",
        "uk": "Указати місцезнаходження...",
        "ru": "Указать местоположение..."
    },
    "Shift + Left Click": {
        "zh_CN": "Shift + 左键单击",
        "it": "Maiusc + Clic sinistro",
        "es": "Mayús + Clic izquierdo",
        "fr": "Maj + Clic gauche",
        "ca": "Maj + Clic esquerre",
        "de": "Umschalt + Linksklick",
        "uk": "Shift + клацання лівою кнопкою",
        "ru": "Shift + левый щелчок"
    },
    "Shortcuts & Tools": {
        "zh_CN": "快捷键与实用工具",
        "it": "Scorciatoie e strumenti",
        "es": "Atajos y herramientas",
        "fr": "Raccourcis et outils",
        "ca": "Dreceres i eines",
        "de": "Tastenkürzel & Werkzeuge",
        "uk": "Скорочення та інструменти",
        "ru": "Сочетания и инструменты"
    },
    "Show Desktop": {
        "zh_CN": "显示桌面",
        "it": "Mostra scrivania",
        "es": "Mostrar escritorio",
        "fr": "Afficher le bureau",
        "ca": "Mostra l'escriptori",
        "de": "Desktop anzeigen",
        "uk": "Показати стільницю",
        "ru": "Показать рабочий стол"
    },
    "Show Trash:": {
        "zh_CN": "显示回收站:",
        "it": "Mostra Cestino:",
        "es": "Mostrar Papelera:",
        "fr": "Afficher la Corbeille :",
        "ca": "Mostra la Paperera:",
        "de": "Papierkorb anzeigen:",
        "uk": "Показувати смітник:",
        "ru": "Показывать корзину:"
    },
    "Show the Trash Bin icon on the dock": {
        "zh_CN": "在停靠栏上显示回收站图标",
        "it": "Mostra l'icona del Cestino sul dock",
        "es": "Muestra el icono de la Papelera en el dock",
        "fr": "Affiche l'icône de la Corbeille sur le dock",
        "ca": "Mostra la icona de la Paperera al dock",
        "de": "Papierkorbsymbol im Dock anzeigen",
        "uk": "Показувати піктограму смітника на доці",
        "ru": "Показывать значок корзины в доке"
    },
    "Shut Down": {
        "zh_CN": "关机",
        "it": "Arresta sistema",
        "es": "Apagar",
        "fr": "Éteindre",
        "ca": "Atura",
        "de": "Herunterfahren",
        "uk": "Вимкнути",
        "ru": "Выключить"
    },
    "Shut Down Computer?": {
        "zh_CN": "关闭计算机？",
        "it": "Spegnere il computer?",
        "es": "¿Apagar ordenador?",
        "fr": "Éteindre l'ordinateur ?",
        "ca": "Voleu apagar l'ordinador?",
        "de": "Computer herunterfahren?",
        "uk": "Вимкнути комп'ютер?",
        "ru": "Выключить компьютер?"
    },
    "Shut Down System": {
        "zh_CN": "关闭计算机",
        "it": "Spegni sistema",
        "es": "Apagar el sistema",
        "fr": "Éteindre le système",
        "ca": "Atura el sistema",
        "de": "System herunterfahren",
        "uk": "Вимкнути систему",
        "ru": "Выключение системы"
    },
    "Silence Notifications": {
        "zh_CN": "静音桌面通知",
        "it": "Silenzia notifiche",
        "es": "Silenciar notificaciones",
        "fr": "Couper les notifications",
        "ca": "Silencia les notificacions",
        "de": "Benachrichtigungen stummschalten",
        "uk": "Вимкнути звук сповіщень",
        "ru": "Отключить уведомления"
    },
    "Skip to next or previous media track": {
        "zh_CN": "切歌至下一曲或上一曲",
        "it": "Passa alla traccia multimediale successiva o precedente",
        "es": "Saltar a la pista multimedia siguiente o anterior",
        "fr": "Passer à la piste multimédia suivante ou précédente",
        "ca": "Salta a la pista següent o anterior",
        "de": "Zum nächsten oder vorherigen Titel wechseln",
        "uk": "Перейти до наступної або попередньої медіадоріжки",
        "ru": "Переход к следующему или предыдущему треку"
    },
    "Smoothly scroll overflowing dock items when capacity is reached": {
        "zh_CN": "图标超出屏幕容纳上限时开启平滑滚轮横向/纵向翻页",
        "it": "Scorri fluidamente gli elementi in eccesso quando il dock raggiunge la capienza",
        "es": "Desplaza suavemente los iconos cuando se supera la capacidad del dock",
        "fr": "Faites défiler fluidement les éléments en débordement lorsque la capacité est atteinte",
        "ca": "Desplaça suaument els elements del dock quan s'arriba a la capacitat màxima",
        "de": "Überzählige Dock-Elemente sanft scrollen, wenn die Kapazität erreicht ist",
        "uk": "Плавно прокручувати елементи дока, що не вміщуються, коли досягнуто межі місткості",
        "ru": "Плавная прокрутка элементов дока, когда они не помещаются"
    },
    "Snow": {
        "zh_CN": "降雪",
        "it": "Neve",
        "es": "Nieve",
        "fr": "Neige",
        "ca": "Neu",
        "de": "Schnee",
        "uk": "Сніг",
        "ru": "Снег"
    },
    "Snow grains": {
        "zh_CN": "雪粒",
        "it": "Granuli di neve",
        "es": "Granos de nieve",
        "fr": "Grains de neige",
        "ca": "Neu granulada",
        "de": "Schneekörner",
        "uk": "Снігова крупа",
        "ru": "Снежная крупа"
    },
    "Snow showers": {
        "zh_CN": "阵雪",
        "it": "Rovesci di neve",
        "es": "Chubascos de nieve",
        "fr": "Averses de neige",
        "ca": "Ruixats de neu",
        "de": "Schneeschauer",
        "uk": "Короткочасний сніг",
        "ru": "Снегопад"
    },
    "Spring-loaded hover (500ms) brings target window to foreground": {
        "zh_CN": "悬停 500 毫秒自动置顶唤醒目标窗口 (悬停弹窗)",
        "it": "La sospensione elastica (500ms) porta la finestra di destinazione in primo piano",
        "es": "La pausa sobre el icono (500ms) trae la ventana objetivo al frente",
        "fr": "Le survol prolongé (500ms) amène la fenêtre cible au premier plan",
        "ca": "L'espera emergent (500 ms) porta la finestra objectiu a primer pla",
        "de": "Schwebefokus (500 ms) bringt das Zielfenster in den Vordergrund",
        "uk": "Наведення курсора (500 мс) виводить цільове вікно на передній план",
        "ru": "Задержка наведения (500 мс) выводит целевое окно на передний план"
    },
    "Not supported by Labwc/wlroots (the zwlr_foreign_toplevel_management_v1 protocol does not expose virtual workspaces)": {
        "zh_CN": "Labwc/wlroots 不支持 (zwlr_foreign_toplevel_management_v1 协议未暴露虚拟工作区)",
        "it": "Non supportato da Labwc/wlroots (il protocollo zwlr_foreign_toplevel_management_v1 non espone i workspace virtuali)",
        "es": "No compatible con Labwc/wlroots (el protocolo zwlr_foreign_toplevel_management_v1 no expone los espacios de trabajo virtuales)",
        "fr": "Non pris en charge par Labwc/wlroots (le protocole zwlr_foreign_toplevel_management_v1 n'expose pas les espaces de travail virtuels)",
        "ca": "No compatible amb Labwc/wlroots (el protocol zwlr_foreign_toplevel_management_v1 no exposa els espais de treball virtuals)",
        "de": "Nicht unterstützt unter Labwc/wlroots (das Protokoll zwlr_foreign_toplevel_management_v1 stellt keine virtuellen Arbeitsflächen bereit)",
        "uk": "Не підтримується в Labwc/wlroots (протокол zwlr_foreign_toplevel_management_v1 не передає віртуальні робочі простори)",
        "ru": "Не поддерживается в Labwc/wlroots (протокол zwlr_foreign_toplevel_management_v1 не передаёт виртуальные рабочие столы)"
    },
    "Not supported by this compositor (virtual workspace membership is not exposed)": {
        "zh_CN": "此混成器不支持 (未暴露虚拟工作区归属信息)",
        "it": "Non supportato da questo compositore (l'appartenenza ai workspace virtuali non è esposta)",
        "es": "No compatible con este compositor (no expone la pertenencia a espacios de trabajo virtuales)",
        "fr": "Non pris en charge par ce compositeur (l'appartenance aux espaces de travail virtuels n'est pas exposée)",
        "ca": "No compatible amb aquest compositor (no exposa la pertinença als espais de treball virtuals)",
        "de": "Von diesem Compositor nicht unterstützt (Zugehörigkeit zu virtuellen Arbeitsflächen wird nicht bereitgestellt)",
        "uk": "Не підтримується цим композитором (належність до віртуальних робочих просторів не передається)",
        "ru": "Не поддерживается этим композитором (принадлежность к виртуальным рабочим столам не передаётся)"
    },
    "Not supported on Windows 7/8 (Virtual Desktops require Windows 10 or newer)": {
        "zh_CN": "Windows 7/8 不支持 (虚拟桌面需要 Windows 10 或更高版本)",
        "it": "Non supportato su Windows 7/8 (i desktop virtuali richiedono Windows 10 o successivo)",
        "es": "No compatible con Windows 7/8 (los escritorios virtuales requieren Windows 10 o posterior)",
        "fr": "Non pris en charge sur Windows 7/8 (les bureaux virtuels nécessitent Windows 10 ou une version ultérieure)",
        "ca": "No compatible amb Windows 7/8 (els escriptoris virtuals requereixen Windows 10 o posterior)",
        "de": "Unter Windows 7/8 nicht unterstützt (Virtuelle Desktops erfordern Windows 10 oder neuer)",
        "uk": "Не підтримується у Windows 7/8 (віртуальні робочі столи потребують Windows 10 або новішої версії)",
        "ru": "Не поддерживается в Windows 7/8 (виртуальные рабочие столы требуют Windows 10 или новее)"
    },
    "Show only windows and running indicators from the current workspace": {
        "zh_CN": "仅显示当前工作区的窗口和运行指示点",
        "it": "Mostra solo le finestre e gli indicatori di esecuzione del workspace corrente",
        "es": "Mostrar solo las ventanas e indicadores de ejecución del espacio de trabajo actual",
        "fr": "Afficher uniquement les fenêtres et indicateurs d'exécution de l'espace de travail actuel",
        "ca": "Mostra només les finestres i els indicadors d'execució de l'espai de treball actual",
        "de": "Nur Fenster und Ausführungsindikatoren der aktuellen Arbeitsfläche anzeigen",
        "uk": "Показувати лише вікна та індикатори запуску поточного робочого простору",
        "ru": "Показывать только окна и индикаторы запуска текущего рабочего стола"
    },
    "Workspace filtering is not supported by this compositor": {
        "zh_CN": "此混成器不支持工作区过滤",
        "it": "Il filtro per workspace non è supportato da questo compositore",
        "es": "El filtrado por espacio de trabajo no es compatible con este compositor",
        "fr": "Le filtrage par espace de travail n'est pas pris en charge par ce compositeur",
        "ca": "El filtratge per espai de treball no és compatible amb aquest compositor",
        "de": "Arbeitsflächen-Filterung wird von diesem Compositor nicht unterstützt",
        "uk": "Фільтрація за робочим простором не підтримується цим композитором",
        "ru": "Фильтрация по рабочим столам не поддерживается этим композитором"
    },
    "Supported operating systems: %s": {
        "zh_CN": "支持的操作系统: %s",
        "it": "Sistemi operativi supportati: %s",
        "es": "Sistemas operativos compatibles: %s",
        "fr": "Systèmes d'exploitation pris en charge : %s",
        "ca": "Sistemes operatius compatibles: %s",
        "de": "Unterstützte Betriebssysteme: %s",
        "uk": "Підтримувані операційні системи: %s",
        "ru": "Поддерживаемые операционные системы: %s"
    },
    "Suspend": {
        "zh_CN": "待机/睡眠",
        "it": "Sospendi",
        "es": "Suspender",
        "fr": "Mettre en veille",
        "ca": "Suspèn",
        "de": "Energie sparen",
        "uk": "Призупинити",
        "ru": "Ждущий режим"
    },
    "Switch User": {
        "zh_CN": "切换用户",
        "it": "Cambia utente",
        "es": "Cambiar de usuario",
        "fr": "Changer d'utilisateur",
        "ca": "Canvia d'usuari",
        "de": "Benutzer wechseln",
        "uk": "Змінити користувача",
        "ru": "Сменить пользователя"
    },
    "Switch to Celsius (°C)": {
        "zh_CN": "切换到摄氏度 (°C)",
        "it": "Passa a Celsius (°C)",
        "es": "Cambiar a Celsius (°C)",
        "fr": "Passer en Celsius (°C)",
        "ca": "Canvia a Celsius (°C)",
        "de": "Zu Celsius (°C) wechseln",
        "uk": "Перемкнути на градуси Цельсія (°C)",
        "ru": "Переключить на Цельсий (°C)"
    },
    "Switch to Fahrenheit (°F)": {
        "zh_CN": "切换到华氏度 (°F)",
        "it": "Passa a Fahrenheit (°F)",
        "es": "Cambiar a Fahrenheit (°F)",
        "fr": "Passer en Fahrenheit (°F)",
        "ca": "Canvia a Fahrenheit (°F)",
        "de": "Zu Fahrenheit (°F) wechseln",
        "uk": "Перемкнути на градуси Фаренгейта (°F)",
        "ru": "Переключить на Фаренгейт (°F)"
    },
    "Switch to another user or login screen": {
        "zh_CN": "切换到其他系统用户或锁屏登录界面",
        "it": "Passa a un altro utente o alla schermata di accesso",
        "es": "Cambiar a otro usuario o pantalla de inicio de sesión",
        "fr": "Changer d'utilisateur ou écran de connexion",
        "ca": "Canvia a un altre usuari o a la pantalla d'inici de sessió",
        "de": "Zu einem anderen Benutzer oder zum Anmeldebildschirm wechseln",
        "uk": "Перейти до іншого користувача або екрана входу",
        "ru": "Переключиться на другого пользователя или экран входа"
    },
    "System Monitor": {
        "zh_CN": "系统监控",
        "it": "Monitor di sistema",
        "es": "Monitor del sistema",
        "fr": "Moniteur système",
        "ca": "Monitor del sistema",
        "de": "Systemmonitor",
        "uk": "Системний монітор",
        "ru": "Системный монитор"
    },
    "System themes cannot be deleted": {
        "zh_CN": "系统预置核心主题无法删除",
        "it": "I temi di sistema non possono essere eliminati",
        "es": "Los temas del sistema no se pueden eliminar",
        "fr": "Les thèmes système ne peuvent pas être supprimés",
        "ca": "Els temes del sistema no es poden suprimir",
        "de": "System-Themes können nicht gelöscht werden",
        "uk": "Системні теми не можна видалити",
        "ru": "Системные темы удалить нельзя"
    },
    "System: %d%% | CPU: %d%% | RAM: %d%% (%.1f / %.1f GB) | Disk: %d%%": {
        "zh_CN": "系统: %d%% | CPU: %d%% | 内存: %d%% (%.1f / %.1f GB) | 磁盘: %d%%",
        "it": "Sistema: %d%% | CPU: %d%% | RAM: %d%% (%.1f / %.1f GB) | Disco: %d%%",
        "es": "Sistema: %d%% | CPU: %d%% | RAM: %d%% (%.1f / %.1f GB) | Disco: %d%%",
        "fr": "Système : %d%% | CPU : %d%% | RAM : %d%% (%.1f / %.1f Go) | Disque : %d%%",
        "ca": "Sistema: %d%% | CPU: %d%% | RAM: %d%% (%.1f / %.1f GB) | Disc: %d%%",
        "de": "System: %d%% | CPU: %d%% | RAM: %d%% (%.1f / %.1f GB) | Datenträger: %d%%",
        "uk": "Система: %d%% | ЦП: %d%% | ОЗП: %d%% (%.1f / %.1f ГБ) | Диск: %d%%",
        "ru": "Система: %d%% | ЦП: %d%% | ОЗУ: %d%% (%.1f / %.1f ГБ) | Диск: %d%%"
    },
    "Target icon size: %dpx.\\n'Scroll on Overflow' is enabled in Behaviour: icons will never shrink, and the dock smoothly scrolls with mouse wheel when items exceed screen space.": {
        "zh_CN": "目标图标大小: %dpx。\\n行为设置中已启用 '超限平滑翻页'：图标绝不会被动缩小，当项目超出屏幕空间时可通过滚轮平滑浏览。",
        "it": "Dimensione icone: %dpx.\\n'Scorrimento per overflow' è abilitato in Comportamento: le icone non si rimpiccioliranno mai e il dock scorre fluidamente con la rotellina quando gli elementi superano lo spazio.",
        "es": "Tamaño de iconos: %dpx.\\n'Desplazamiento por desbordamiento' activado: los iconos nunca se encogerán y el dock se desplazará suavemente.",
        "fr": "Taille d'icône : %dpx.\\n'Défilement par débordement' activé : les icônes ne rétréciront jamais et le dock défile fluidement avec la molette.",
        "ca": "Mida d'icona objectiu: %dpx.\\nEl 'Desplaçament per desbordament' està activat a Comportament: les icones mai no s'encongiran i el dock es desplaçarà suaument amb la roda del ratolí quan els elements superin l'espai de pantalla.",
        "de": "Zielgröße der Symbole: %d Pixel.\n'Überlauf-Scrollen' ist unter Verhalten aktiviert: Symbole werden niemals verkleinert und das Dock scrollt flüssig mit dem Mausrad, wenn die Bildschirmfläche nicht ausreicht.",
        "uk": "Цільовий розмір піктограм: %d пікс.\\nУвімкнено «Прокручування при переповненні» в розділі «Поведінка»: піктограми ніколи не зменшуватимуться, а док плавно прокручується колесом миші, коли елементи не вміщуються на екрані.",
        "ru": "Целевой размер значков: %d пикс.\nВ разделе «Поведение» включена «Прокрутка при переполнении»: значки никогда не уменьшаются, а док плавно прокручивается колёсиком мыши, если элементы не помещаются на экране."
    },
    "Target icon size: %dpx.\\nFits comfortably on screen (screen capacity limit: %dpx before auto-shrinking activates).": {
        "zh_CN": "目标图标大小: %dpx。\\n完全舒适适应屏幕 (触发自动缩小的临界上限为 %dpx)。",
        "it": "Dimensione icone: %dpx.\\nEntra perfettamente nello schermo (limite capienza: %dpx prima che si attivi il rimpicciolimento automatico).",
        "es": "Tamaño de iconos: %dpx.\\nCabe cómodamente en pantalla (límite: %dpx antes de encogerse automáticamente).",
        "fr": "Taille d'icône : %dpx.\\nTient confortablement sur l'écran (limite : %dpx avant rétrécissement automatique).",
        "ca": "Mida d'icona objectiu: %dpx.\\nCap còmodament a la pantalla (límit de capacitat de la pantalla: %dpx abans que s'activi la reducció automàtica).",
        "de": "Zielgröße der Symbole: %d Pixel.\nPasst problemlos auf den Bildschirm (Kapazitätsgrenze: %d Pixel, bevor die automatische Verkleinerung aktiviert wird).",
        "uk": "Цільовий розмір піктограм: %d пікс.\\nКомфортно вміщується на екрані (ліміт екрана: %d пікс. до початку автозменшення).",
        "ru": "Целевой размер значков: %d пикс.\nСвободно помещается на экране (предел экрана до включения автоуменьшения: %d пикс.)."
    },
    "The archive contains multiple themes. Select which ones to install:": {
        "zh_CN": "该压缩包包含多个主题。请选择要安装的主题:",
        "it": "L'archivio contiene più temi. Seleziona quali installare:",
        "es": "El archivo contiene varios temas. Seleccione cuáles instalar:",
        "fr": "L'archive contient plusieurs thèmes. Sélectionnez ceux à installer :",
        "ca": "L'arxiu conté diversos temes. Seleccioneu quins voleu instal·lar:",
        "de": "Das Archiv enthält mehrere Themes. Wählen Sie aus, welche installiert werden sollen:",
        "uk": "Архів містить кілька тем. Виберіть, які встановити:",
        "ru": "Архив содержит несколько тем. Выберите, какие установить:"
    },
    "Theme Archives (*.zip, *.tar.gz, *.tar.xz, *.theme)": {
        "zh_CN": "主题压缩包 (*.zip, *.tar.gz, *.tar.xz, *.theme)",
        "it": "Archivi di temi (*.zip, *.tar.gz, *.tar.xz, *.theme)",
        "es": "Archivos de temas (*.zip, *.tar.gz, *.tar.xz, *.theme)",
        "fr": "Archives de thèmes (*.zip, *.tar.gz, *.tar.xz, *.theme)",
        "ca": "Arxius de temes (*.zip, *.tar.gz, *.tar.xz, *.theme)",
        "de": "Theme-Archive (*.zip, *.tar.gz, *.tar.xz, *.theme)",
        "uk": "Архіви тем (*.zip, *.tar.gz, *.tar.xz, *.theme)",
        "ru": "Архивы тем (*.zip, *.tar.gz, *.tar.xz, *.theme)"
    },
    "Thunderstorm": {
        "zh_CN": "雷阵雨",
        "it": "Temporale",
        "es": "Tormenta",
        "fr": "Orage",
        "ca": "Tempesta",
        "de": "Gewitter",
        "uk": "Гроза",
        "ru": "Гроза"
    },
    "Thunderstorm with hail": {
        "zh_CN": "雷阵雨伴有冰雹",
        "it": "Temporale con grandine",
        "es": "Tormenta con granizo",
        "fr": "Orage avec grêle",
        "ca": "Tempesta amb pedra",
        "de": "Gewitter mit Hagel",
        "uk": "Гроза з градом",
        "ru": "Гроза с градом"
    },
    "Today": {
        "zh_CN": "今天",
        "it": "Oggi",
        "es": "Hoy",
        "fr": "Aujourd'hui",
        "ca": "Avui",
        "de": "Heute",
        "uk": "Сьогодні",
        "ru": "Сегодня"
    },
    "Toggle desktop notifications and Do Not Disturb mode": {
        "zh_CN": "快速切换桌面通知提醒与请勿打扰免打扰模式",
        "it": "Attiva o disattiva le notifiche desktop e la modalità Non disturbare",
        "es": "Alternar notificaciones de escritorio y modo No molestar",
        "fr": "Basculer les notifications de bureau et le mode Ne pas déranger",
        "ca": "Commuta les notificacions d'escriptori i el mode No molesteu",
        "de": "Desktop-Benachrichtigungen und Nicht-stören-Modus umschalten",
        "uk": "Перемикання сповіщень стільниці та режиму «Не турбувати»",
        "ru": "Включение и выключение уведомлений рабочего стола и режима «Не беспокоить»"
    },
    "Trash": {
        "zh_CN": "回收站",
        "it": "Cestino",
        "es": "Papelera",
        "fr": "Corbeille",
        "ca": "Paperera",
        "de": "Papierkorb",
        "uk": "Смітник",
        "ru": "Корзина"
    },
    "Trash (%u items)": {
        "zh_CN": "回收站 (%u 项)",
        "it": "Cestino (%u elementi)",
        "es": "Papelera (%u elementos)",
        "fr": "Corbeille (%u éléments)",
        "ca": "Paperera (%u elements)",
        "de": "Papierkorb (%u Elemente)",
        "uk": "Смітник (елементів: %u)",
        "ru": "Корзина (объектов: %u)"
    },
    "Trash (1 item)": {
        "zh_CN": "回收站 (1 项)",
        "it": "Cestino (1 elemento)",
        "es": "Papelera (1 elemento)",
        "fr": "Corbeille (1 élément)",
        "ca": "Paperera (1 element)",
        "de": "Papierkorb (1 Element)",
        "uk": "Смітник (1 елемент)",
        "ru": "Корзина (1 объект)"
    },
    "Trash (Empty)": {
        "zh_CN": "回收站 (空)",
        "it": "Cestino (Vuoto)",
        "es": "Papelera (Vacía)",
        "fr": "Corbeille (Vide)",
        "ca": "Paperera (Buida)",
        "de": "Papierkorb (Leer)",
        "uk": "Смітник (порожній)",
        "ru": "Корзина (пусто)"
    },
    "Un_mute": {
        "zh_CN": "取消静音(_M)",
        "it": "Riattiva a_udio",
        "es": "Des_activar silencio",
        "fr": "Réactiver le _son",
        "ca": "Desactiva el silenci(_M)",
        "de": "Ton _einschalten",
        "uk": "Увімкнути з_вук",
        "ru": "_Включить звук"
    },
    "Units:": {
        "zh_CN": "温度单位:",
        "it": "Unità:",
        "es": "Unidades:",
        "fr": "Unités :",
        "ca": "Unitats:",
        "de": "Einheiten:",
        "uk": "Одиниці:",
        "ru": "Единицы:"
    },
    "Unpin / remove launcher from dock (with poof animation)": {
        "zh_CN": "取消固定 / 将启动器拖出停靠栏删除 (带有青烟消散动画)",
        "it": "Sblocca / rimuovi lanciatore dal dock (con animazione di fumo)",
        "es": "Desanclar / quitar lanzador del dock (con animación de humo)",
        "fr": "Détacher / retirer le lanceur du dock (avec animation de fumée)",
        "ca": "Desancora / elimina el llançador del dock (amb animació d'esvaïment)",
        "de": "Starter aus dem Dock lösen / entfernen (mit Verschwinde-Animation)",
        "uk": "Відкріпити / вилучити запускач із дока (з анімацією «пуф»)",
        "ru": "Открепление / удаление значка запуска из дока (с анимацией исчезновения)"
    },
    "Updating weather...": {
        "zh_CN": "正在更新天气...",
        "it": "Aggiornamento meteo in corso...",
        "es": "Actualizando el tiempo...",
        "fr": "Mise à jour de la météo...",
        "ca": "S'està actualitzant el temps...",
        "de": "Wetter wird aktualisiert...",
        "uk": "Оновлення погоди...",
        "ru": "Обновление погоды..."
    },
    "User Guide...": {
        "zh_CN": "用户指南...",
        "it": "Guida utente...",
        "es": "Guía de usuario...",
        "fr": "Guide de l'utilisateur...",
        "ca": "Guia d'usuari...",
        "de": "Benutzerhandbuch...",
        "uk": "Посібник користувача...",
        "ru": "Руководство пользователя..."
    },
    "Violent rain showers": {
        "zh_CN": "狂暴阵雨",
        "it": "Nubifragio / Rovesci violenti",
        "es": "Chubascos torrenciales",
        "fr": "Averses violentes",
        "ca": "Ruixats violents",
        "de": "Heftige Regenschauer",
        "uk": "Сильні зливи",
        "ru": "Сильный ливень"
    },
    "Volume": {
        "zh_CN": "音量",
        "it": "Volume",
        "es": "Volumen",
        "fr": "Volume",
        "ca": "Volum",
        "de": "Lautstärke",
        "uk": "Гучність",
        "ru": "Громкость"
    },
    "Volume: %d%%": {
        "zh_CN": "音量: %d%%",
        "it": "Volume: %d%%",
        "es": "Volumen: %d%%",
        "fr": "Volume : %d%%",
        "ca": "Volum: %d%%",
        "de": "Lautstärke: %d%%",
        "uk": "Гучність: %d%%",
        "ru": "Громкость: %d%%"
    },
    "Volume: %d%% (Muted)": {
        "zh_CN": "音量: %d%% (静音)",
        "it": "Volume: %d%% (Disattivato)",
        "es": "Volumen: %d%% (Silenciado)",
        "fr": "Volume : %d%% (Muet)",
        "ca": "Volum: %d%% (Silenciat)",
        "de": "Lautstärke: %d%% (Stumm)",
        "uk": "Гучність: %d%% (вимкнено)",
        "ru": "Громкость: %d%% (звук выключен)"
    },
    "WayPlank Preferences": {
        "zh_CN": "WayPlank 首选项",
        "it": "Preferenze di WayPlank",
        "es": "Preferencias de WayPlank",
        "fr": "Préférences de WayPlank",
        "ca": "Preferències de WayPlank",
        "de": "WayPlank-Einstellungen",
        "uk": "Параметри WayPlank",
        "ru": "Параметры WayPlank"
    },
    "WayPlank Shortcuts & Gestures": {
        "zh_CN": "WayPlank 快捷键与手势指南",
        "it": "Scorciatoie e gesti di WayPlank",
        "es": "Atajos y gestos de WayPlank",
        "fr": "Raccourcis et gestes de WayPlank",
        "ca": "Dreceres i gestos de WayPlank",
        "de": "WayPlank Tastenkürzel &amp; Gesten",
        "uk": "Скорочення та жести WayPlank",
        "ru": "Сочетания клавиш и жесты WayPlank"
    },
    "Weather": {
        "zh_CN": "天气",
        "it": "Meteo",
        "es": "Tiempo",
        "fr": "Météo",
        "ca": "Temps",
        "de": "Wetter",
        "uk": "Погода",
        "ru": "Погода"
    },
    "Weather Forecast": {
        "zh_CN": "天气预报",
        "it": "Previsioni meteo",
        "es": "Pronóstico del tiempo",
        "fr": "Prévisions météo",
        "ca": "Previsió del temps",
        "de": "Wettervorhersage",
        "uk": "Прогноз погоди",
        "ru": "Прогноз погоды"
    },
    "Weather Location Settings": {
        "zh_CN": "天气城市与位置设置",
        "it": "Impostazioni posizione meteo",
        "es": "Ajustes de ubicación del tiempo",
        "fr": "Paramètres d'emplacement météo",
        "ca": "Configuració de la ubicació del temps",
        "de": "Wetter-Standorteinstellungen",
        "uk": "Параметри місцезнаходження для погоди",
        "ru": "Местоположение для погоды"
    },
    "Wi-Fi: %s (%d%%)": {
        "zh_CN": "Wi-Fi: %s (%d%%)",
        "it": "Wi-Fi: %s (%d%%)",
        "es": "Wi-Fi: %s (%d%%)",
        "fr": "Wi-Fi : %s (%d%%)",
        "ca": "Wi-Fi: %s (%d%%)",
        "de": "Wi-Fi: %s (%d%%)",
        "uk": "Wi-Fi: %s (%d%%)",
        "ru": "Wi-Fi: %s (%d%%)"
    },
    "Wi-Fi: %s (%d%%) - %s": {
        "zh_CN": "Wi-Fi: %s (%d%%) - %s",
        "it": "Wi-Fi: %s (%d%%) - %s",
        "es": "Wi-Fi: %s (%d%%) - %s",
        "fr": "Wi-Fi : %s (%d%%) - %s",
        "ca": "Wi-Fi: %s (%d%%) - %s",
        "de": "Wi-Fi: %s (%d%%) - %s",
        "uk": "Wi-Fi: %s (%d%%) - %s",
        "ru": "Wi-Fi: %s (%d%%) - %s"
    },
    "Wired Connection": {
        "zh_CN": "有线网络连接",
        "it": "Connessione via cavo",
        "es": "Conexión cableada",
        "fr": "Connexion filaire",
        "ca": "Connexió per cable",
        "de": "LAN-Verbindung",
        "uk": "Дротове з'єднання",
        "ru": "Проводное подключение"
    },
    "Workspace filtering is not yet supported under Wayland": {
        "zh_CN": "工作区独立过滤功能在当前 Wayland 规范下暂未开放",
        "it": "Il filtraggio per spazio di lavoro non è ancora supportato su Wayland",
        "es": "El filtrado por espacio de trabajo aún no es compatible en Wayland",
        "fr": "Le filtrage par espace de travail n'est pas encore pris en charge sous Wayland",
        "ca": "El filtratge per àrea de treball encara no és compatible amb Wayland",
        "de": "Arbeitsbereichsfilterung wird unter Wayland noch nicht unterstützt",
        "uk": "Фільтрація за робочими просторами ще не підтримується у Wayland"
    },
    "_About": {
        "zh_CN": "关于(_A)",
        "it": "Inform_azioni",
        "es": "_Acerca de",
        "fr": "À _propos",
        "ca": "_Quant a",
        "de": "_Über",
        "uk": "_Про програму",
        "ru": "_О программе"
    },
    "_Analog Clock": {
        "zh_CN": "模拟时钟(_A)",
        "it": "Orologio _analogico",
        "es": "Reloj _analógico",
        "fr": "Horloge _analogique",
        "ca": "Rellotge _analògic",
        "de": "_Analoge Uhr",
        "uk": "_Аналоговий годинник",
        "ru": "_Аналоговые часы"
    },
    "_Appearance...": {
        "zh_CN": "外观(_A)...",
        "it": "_Aspetto...",
        "es": "_Apariencia...",
        "fr": "_Apparence...",
        "ca": "_Aparença...",
        "de": "_Darstellung...",
        "uk": "_Вигляд...",
        "ru": "_Внешний вид..."
    },
    "_Audio Settings...": {
        "zh_CN": "声音设置(_A)...",
        "it": "Impostazioni _audio...",
        "es": "Ajustes de _audio...",
        "fr": "Paramètres _audio...",
        "ca": "Configuració d'_àudio...",
        "de": "_Audioeinstellungen...",
        "uk": "_Параметри звуку...",
        "ru": "Параметры _звука..."
    },
    "_Battery": {
        "zh_CN": "电池(_B)",
        "it": "_Batteria",
        "es": "_Batería",
        "fr": "_Batterie",
        "ca": "_Bateria",
        "de": "_Akku",
        "uk": "_Акумулятор",
        "ru": "_Батарея"
    },
    "_Behaviour...": {
        "zh_CN": "行为(_B)...",
        "it": "_Comportamento...",
        "es": "_Comportamiento...",
        "fr": "Com_portement...",
        "ca": "Com_portament...",
        "de": "_Verhalten...",
        "uk": "_Поведінка...",
        "ru": "_Поведение..."
    },
    "_Browse File...": {
        "zh_CN": "浏览文件(_B)...",
        "it": "_Sfoglia file...",
        "es": "_Examinar archivo...",
        "fr": "_Parcourir les fichiers...",
        "ca": "_Navega pel fitxer...",
        "de": "_Datei auswählen...",
        "uk": "_Вибрати файл...",
        "ru": "_Выбрать файл..."
    },
    "_CPU / RAM Monitor": {
        "zh_CN": "CPU / 内存监控(_C)",
        "it": "Monitor _CPU / RAM",
        "es": "Monitor _CPU / RAM",
        "fr": "Moniteur _CPU / RAM",
        "ca": "Monitor _CPU / RAM",
        "de": "_CPU-/RAM-Monitor",
        "uk": "Монітор _ЦП / ОЗП",
        "ru": "Монитор _ЦП / ОЗУ"
    },
    "_Cancel": {
        "zh_CN": "取消(_C)",
        "it": "_Annulla",
        "es": "_Cancelar",
        "fr": "_Annuler",
        "ca": "_Cancel·la",
        "de": "_Abbrechen",
        "uk": "_Скасувати",
        "ru": "_Отмена"
    },
    "_Close": {
        "zh_CN": "关闭(_C)",
        "it": "_Chiudi",
        "es": "_Cerrar",
        "fr": "_Fermer",
        "ca": "_Tanca",
        "de": "_Schließen",
        "uk": "_Закрити",
        "ru": "_Закрыть"
    },
    "_Copy Time": {
        "zh_CN": "复制时间(_C)",
        "it": "_Copia ora",
        "es": "_Copiar hora",
        "fr": "_Copier l'heure",
        "ca": "_Copia l'hora",
        "de": "_Zeit kopieren",
        "uk": "_Копіювати час",
        "ru": "_Копировать время"
    },
    "_Digital Clock": {
        "zh_CN": "数字时钟(_D)",
        "it": "Orologio _digitale",
        "es": "Reloj _digital",
        "fr": "Horloge _numérique",
        "ca": "Rellotge _digital",
        "de": "_Digitale Uhr",
        "uk": "_Цифровий годинник",
        "ru": "_Цифровые часы"
    },
    "_Display Settings...": {
        "zh_CN": "显示设置(_D)...",
        "it": "Impostazioni _schermo...",
        "es": "Ajustes de _pantalla...",
        "fr": "Paramètres d'_affichage...",
        "ca": "Configuració de la _pantalla...",
        "de": "_Anzeigeeinstellungen...",
        "uk": "Параметри _дисплея...",
        "ru": "Параметры _дисплея..."
    },
    "_Do Not Disturb": {
        "zh_CN": "请勿打扰(_D)",
        "it": "Non _disturbare",
        "es": "No _molestar",
        "fr": "Ne pas _déranger",
        "ca": "No _molesteu",
        "de": "_Nicht stören",
        "uk": "_Не турбувати",
        "ru": "_Не беспокоить"
    },
    "_Docklets": {
        "zh_CN": "插件(_D)",
        "it": "_Docklet",
        "es": "_Docklets",
        "fr": "_Docklets",
        "ca": "_Docklets",
        "de": "_Docklets",
        "uk": "_Докліти",
        "ru": "_Доклеты"
    },
    "_Docklets...": {
        "zh_CN": "插件(_D)...",
        "it": "_Docklet...",
        "es": "_Docklets...",
        "fr": "_Docklets...",
        "ca": "_Docklets...",
        "de": "_Docklets...",
        "uk": "_Докліти...",
        "ru": "_Доклеты..."
    },
    "_Empty Trash": {
        "zh_CN": "清空回收站(_E)",
        "it": "_Svuota cestino",
        "es": "_Vaciar papelera",
        "fr": "_Vider la corbeille",
        "ca": "_Buida la paperera",
        "de": "_Papierkorb leeren",
        "uk": "_Очистити смітник",
        "ru": "_Очистить корзину"
    },
    "_Install": {
        "zh_CN": "安装(_I)",
        "it": "_Installa",
        "es": "_Instalar",
        "fr": "_Installer",
        "ca": "_Instal·la",
        "de": "_Installieren",
        "uk": "_Встановити",
        "ru": "_Установить"
    },
    "_Keep in Dock": {
        "zh_CN": "固定到 Dock(_K)",
        "it": "_Mantieni nel dock",
        "es": "_Mantener en el dock",
        "fr": "_Garder dans le dock",
        "ca": "_Mantén al dock",
        "de": "Im Dock _behalten",
        "uk": "_Залишити в доку",
        "ru": "_Оставить в доке"
    },
    "_Lock Screen": {
        "zh_CN": "锁定屏幕(_L)",
        "it": "B_locca schermo",
        "es": "B_loquear pantalla",
        "fr": "Verroui_ller l'écran",
        "ca": "B_loca la pantalla",
        "de": "Bildschirm _sperren",
        "uk": "_Заблокувати екран",
        "ru": "_Заблокировать экран"
    },
    "_Media Player": {
        "zh_CN": "媒体播放器(_M)",
        "it": "Lettore _multimediale",
        "es": "Reproductor _multimedia",
        "fr": "Lecteur _multimédia",
        "ca": "Reproductor _multimèdia",
        "de": "_Medienplayer",
        "uk": "_Медіапрогравач",
        "ru": "_Медиаплеер"
    },
    "_Mute": {
        "zh_CN": "静音(_M)",
        "it": "_Silenzioso",
        "es": "_Silenciar",
        "fr": "_Muet",
        "ca": "_Silencia",
        "de": "_Stumm schalten",
        "uk": "Вимкнути з_вук",
        "ru": "_Выключить звук"
    },
    "_Network / Wi-Fi": {
        "zh_CN": "网络 / Wi-Fi(_N)",
        "it": "_Rete / Wi-Fi",
        "es": "_Red / Wi-Fi",
        "fr": "_Réseau / Wi-Fi",
        "ca": "_Xarxa / Wi-Fi",
        "de": "_Netzwerk / WLAN",
        "uk": "_Мережа / Wi-Fi",
        "ru": "_Сеть / Wi-Fi"
    },
    "_Network Settings...": {
        "zh_CN": "网络设置(_N)...",
        "it": "Impostazioni _rete...",
        "es": "Ajustes de _red...",
        "fr": "Paramètres _réseau...",
        "ca": "Configuració de _xarxa...",
        "de": "_Netzwerkeinstellungen...",
        "uk": "Параметри _мережі...",
        "ru": "Параметры _сети..."
    },
    "_New Window": {
        "zh_CN": "新建窗口(_N)",
        "it": "_Nuova finestra",
        "es": "_Nueva ventana",
        "fr": "_Nouvelle fenêtre",
        "ca": "_Nova finestra",
        "de": "_Neues Fenster",
        "uk": "_Нове вікно",
        "ru": "_Новое окно"
    },
    "_Next Track": {
        "zh_CN": "下一曲(_N)",
        "it": "Traccia s_uccessiva",
        "es": "Pista s_iguiente",
        "fr": "Piste s_uivante",
        "ca": "Pista s_egüent",
        "de": "_Nächster Titel",
        "uk": "_Наступна доріжка",
        "ru": "_Следующий трек"
    },
    "_Notification Settings...": {
        "zh_CN": "通知设置(_N)...",
        "it": "Impostazioni _notifiche...",
        "es": "Ajustes de _notificaciones...",
        "fr": "Paramètres des _notifications...",
        "ca": "Configuració de _notificacions...",
        "de": "_Benachrichtigungseinstellungen...",
        "uk": "_Параметри сповіщень...",
        "ru": "Параметры _уведомлений..."
    },
    "_Open": {
        "zh_CN": "打开(_O)",
        "it": "_Apri",
        "es": "_Abrir",
        "fr": "_Ouvrir",
        "ca": "_Obre",
        "de": "_Öffnen",
        "uk": "_Відкрити",
        "ru": "_Открыть"
    },
    "_Open Trash": {
        "zh_CN": "打开回收站(_O)",
        "it": "_Apri cestino",
        "es": "_Abrir papelera",
        "fr": "_Ouvrir la corbeille",
        "ca": "_Obre la paperera",
        "de": "_Papierkorb öffnen",
        "uk": "_Відкрити смітник",
        "ru": "_Открыть корзину"
    },
    "_Open in File Browser": {
        "zh_CN": "在文件管理器中打开(_O)",
        "it": "_Apri nel gestore file",
        "es": "_Abrir en el explorador de archivos",
        "fr": "_Ouvrir dans le gestionnaire de fichiers",
        "ca": "_Obre al gestor de fitxers",
        "de": "Im Dateimanager _öffnen",
        "uk": "_Відкрити у файловому менеджері",
        "ru": "_Открыть в файловом менеджере"
    },
    "_Power Settings...": {
        "zh_CN": "电源设置(_P)...",
        "it": "Impostazioni _alimentazione...",
        "es": "Ajustes de _energía...",
        "fr": "Paramètres d'_alimentation...",
        "ca": "Configuració d'_energia...",
        "de": "_Energieeinstellungen...",
        "uk": "Параметри _живлення...",
        "ru": "Параметры _питания..."
    },
    "_Preferences": {
        "zh_CN": "首选项(_P)",
        "it": "_Preferenze",
        "es": "_Preferencias",
        "fr": "_Préférences",
        "ca": "_Preferències",
        "de": "_Einstellungen",
        "uk": "_Параметри",
        "ru": "_Параметры"
    },
    "_Preferences...": {
        "zh_CN": "首选项(_P)...",
        "it": "_Preferenze...",
        "es": "_Preferencias...",
        "fr": "_Préférences...",
        "ca": "_Preferències...",
        "de": "_Einstellungen...",
        "uk": "_Параметри...",
        "ru": "_Параметры..."
    },
    "_Quit": {
        "zh_CN": "退出(_Q)",
        "it": "_Esci",
        "es": "_Salir",
        "fr": "_Quitter",
        "ca": "_Surt",
        "de": "_Beenden",
        "uk": "_Завершити",
        "ru": "_Выход"
    },
    "_Removable Drives": {
        "zh_CN": "可移动驱动器(_R)",
        "it": "Unità _rimovibili",
        "es": "Unidades _extraíbles",
        "fr": "Lecteurs _amovibles",
        "ca": "Unitats _extraïbles",
        "de": "_Wechseldatenträger",
        "uk": "_Знімні диски",
        "ru": "Съёмные _накопители"
    },
    "_Remove from Dock": {
        "zh_CN": "从 Dock 移除(_R)",
        "it": "_Rimuovi dal dock",
        "es": "_Eliminar del dock",
        "fr": "_Retirer du dock",
        "ca": "_Elimina del dock",
        "de": "Aus dem Dock _entfernen",
        "uk": "_Вилучити з дока",
        "ru": "_Удалить из дока"
    },
    "_Restart...": {
        "zh_CN": "重启(_R)...",
        "it": "_Riavvia...",
        "es": "_Reiniciar...",
        "fr": "_Redémarrer...",
        "ca": "_Reinicia...",
        "de": "_Neu starten...",
        "uk": "_Перезавантажити...",
        "ru": "_Перезагрузить..."
    },
    "_Screen Brightness": {
        "zh_CN": "屏幕亮度(_S)",
        "it": "Luminosità _schermo",
        "es": "Brillo de _pantalla",
        "fr": "Luminosité de l'_écran",
        "ca": "Brillantor de la _pantalla",
        "de": "_Bildschirmhelligkeit",
        "uk": "_Яскравість екрана",
        "ru": "_Яркость экрана"
    },
    "_Screenshot": {
        "zh_CN": "截屏(_S)",
        "it": "_Schermata",
        "es": "_Captura de pantalla",
        "fr": "_Capture d'écran",
        "ca": "_Captura de pantalla",
        "de": "_Bildschirmfoto",
        "uk": "_Знімок екрана",
        "ru": "_Снимок экрана"
    },
    "_Session / Power": {
        "zh_CN": "电源与会话(_S)",
        "it": "_Sessione / Alimentazione",
        "es": "_Sesión / Energía",
        "fr": "_Session / Alimentation",
        "ca": "_Sessió / Energia",
        "de": "_Sitzung / Energie",
        "uk": "_Сеанс / Живлення",
        "ru": "_Сеанс / питание"
    },
    "_Shortcuts & Gestures...": {
        "zh_CN": "快捷键与手势(_S)...",
        "it": "_Scorciatoie e gesti...",
        "es": "_Atajos y gestos...",
        "fr": "_Raccourcis et gestes...",
        "ca": "_Dreceres i gestos...",
        "de": "_Tastenkürzel & Gesten...",
        "uk": "_Скорочення та жести...",
        "ru": "_Сочетания клавиш и жесты..."
    },
    "_Show / Hide Desktop": {
        "zh_CN": "显示 / 隐藏桌面(_S)",
        "it": "_Mostra / Nascondi scrivania",
        "es": "_Mostrar / Ocultar escritorio",
        "fr": "_Afficher / Masquer le bureau",
        "ca": "_Mostra / Amaga l'escriptori",
        "de": "_Desktop anzeigen / ausblenden",
        "uk": "_Показати / сховати стільницю",
        "ru": "_Показать / скрыть рабочий стол"
    },
    "_Show Desktop": {
        "zh_CN": "显示桌面(_S)",
        "it": "_Mostra scrivania",
        "es": "_Mostrar escritorio",
        "fr": "_Afficher le bureau",
        "ca": "_Mostra l'escriptori",
        "de": "_Desktop anzeigen",
        "uk": "_Показати стільницю",
        "ru": "_Показать рабочий стол"
    },
    "_Shut Down...": {
        "zh_CN": "关机(_S)...",
        "it": "_Arresta...",
        "es": "_Apagar...",
        "fr": "_Éteindre...",
        "ca": "_Atura...",
        "de": "_Herunterfahren...",
        "uk": "_Вимкнути...",
        "ru": "_Выключить..."
    },
    "_Suspend": {
        "zh_CN": "待机/睡眠(_S)",
        "it": "_Sospendi",
        "es": "_Suspender",
        "fr": "Mettre en _veille",
        "ca": "_Suspèn",
        "de": "_Energie sparen",
        "uk": "_Призупинити",
        "ru": "_Ждущий режим"
    },
    "_Switch User...": {
        "zh_CN": "切换用户(_S)...",
        "it": "_Cambia utente...",
        "es": "_Cambiar de usuario...",
        "fr": "_Changer d'utilisateur...",
        "ca": "_Canvia d'usuari...",
        "de": "_Benutzer wechseln...",
        "uk": "_Змінити користувача...",
        "ru": "_Сменить пользователя..."
    },
    "_System Monitor...": {
        "zh_CN": "系统监控(_S)...",
        "it": "_Monitor di sistema...",
        "es": "_Monitor del sistema...",
        "fr": "_Moniteur système...",
        "ca": "_Monitor del sistema...",
        "de": "_Systemmonitor...",
        "uk": "_Системний монітор...",
        "ru": "_Системный монитор..."
    },
    "_Trash": {
        "zh_CN": "回收站(_T)",
        "it": "_Cestino",
        "es": "_Papelera",
        "fr": "_Corbeille",
        "ca": "_Paperera",
        "de": "_Papierkorb",
        "uk": "_Смітник",
        "ru": "_Корзина"
    },
    "_Volume Control": {
        "zh_CN": "音量控制(_V)",
        "it": "Controllo _volume",
        "es": "Control de _volumen",
        "fr": "Contrôle du _volume",
        "ca": "Control de _volum",
        "de": "_Lautstärkeregelung",
        "uk": "Керування _гучністю",
        "ru": "_Регулятор громкости"
    },
    "_Weather Forecast": {
        "zh_CN": "天气预报(_W)",
        "it": "Previsioni _meteo",
        "es": "Pronóstico del _tiempo",
        "fr": "Prévisions _météo",
        "ca": "Previsió del _temps",
        "de": "_Wettervorhersage",
        "uk": "_Прогноз погоди",
        "ru": "_Прогноз погоды"
    },
    "e.g. Rome, London, New York...": {
        "zh_CN": "例如: 北京, 上海, 广州, 深圳, 罗马...",
        "it": "es. Roma, Londra, New York...",
        "es": "ej. Madrid, Barcelona, Londres...",
        "fr": "ex. Paris, Lyon, Londres...",
        "ca": "p. ex. Barcelona, Roma, Londres...",
        "de": "z. B. Berlin, München, Wien...",
        "uk": "напр. Київ, Львів, Одеса...",
        "ru": "например: Москва, Лондон, Нью-Йорк..."
    },
    "translator-credits": {
        "zh_CN": "史有虎 (IFtiger-hu) <2212363803@qq.com>",
        "it": "Sergio Melas <sergiomelas@gmail.com>",
        "es": "Sergio Melas <sergiomelas@gmail.com>",
        "fr": "Sergio Melas <sergiomelas@gmail.com>",
        "ca": "Sergio Melas <sergiomelas@gmail.com>",
        "de": "Renate Schwiedernoch <renate.schwiedernoch@gmail.com>",
        "uk": "Michailo Buchko <mixabuchko@gmail.com>",
        "ru": "sfs <sfslinux@gmail.com>"
    },
    "ℹ️ Leave blank (or click ✖ to clear) to re-detect your location using IP.": {
        "zh_CN": "ℹ️ 留空 (或点击 ✖ 清空) 可通过公网 IP 自动重新检测所在城市。",
        "it": "ℹ️ Lascia vuoto (o fai clic su ✖) per rilevare nuovamente la posizione tramite IP.",
        "es": "ℹ️ Deje en blanco (o haga clic en ✖) para redetectar la ubicación por IP.",
        "fr": "ℹ️ Laissez vide (ou cliquez sur ✖) pour redétecter l'emplacement par IP.",
        "ca": "ℹ️ Deixeu-ho en blanc (o feu clic a ✖ per netejar) per redetectar la vostra ubicació mitjançant IP.",
        "de": "ℹ️ Leer lassen (oder auf ✖ klicken), um den Standort über die IP-Adresse erneut zu erkennen.",
        "uk": "ℹ️ Залиште поле порожнім (або натисніть ✖), щоб повторно визначити місцезнаходження за IP.",
        "ru": "ℹ️ Оставьте пустым (или нажмите ✖ для очистки), чтобы определить местоположение по IP."
    },
    "⚙️ Location...": {
        "zh_CN": "⚙️ 设置城市...",
        "it": "⚙️ Posizione...",
        "es": "⚙️ Ubicación...",
        "fr": "⚙️ Emplacement...",
        "ca": "⚙️ Ubicació...",
        "de": "⚙️ Standort...",
        "uk": "⚙️ Місцезнаходження...",
        "ru": "⚙️ Местоположение..."
    },
    "⚠️ Icon size set to %dpx, but clamped to %dpx by screen space.\\nIcons will auto-shrink to fit on screen.\\nTo unlock larger sizes without shrinking, enable 'Scroll on Overflow' in Behaviour.": {
        "zh_CN": "⚠️ 图标大小设定为 %dpx，但因屏幕空间不足被强制约束在 %dpx。\\n图标会自动缩小以容纳在屏幕内。\\n若要无视屏幕限制解锁更大图标尺寸，请在 '行为' 中启用 '超限平滑翻页'。",
        "it": "⚠️ Dimensione icone impostata a %dpx, ma limitata a %dpx dallo spazio.\\nLe icone si rimpiccioliscono automaticamente per entrare nello schermo.\\nPer sbloccare dimensioni maggiori, abilita 'Scorrimento per overflow' in Comportamento.",
        "es": "⚠️ Tamaño de icono establecido en %dpx, pero limitado a %dpx.\\nLos iconos se encogerán automáticamente.\\nPara desbloquear tamaños mayores, active 'Desplazamiento por desbordamiento'.",
        "fr": "⚠️ Taille d'icône réglée sur %dpx, mais limitée à %dpx.\\nLes icônes rétrécissent automatiquement.\\nPour débloquer de plus grandes tailles, activez le 'Défilement par débordement'.",
        "ca": "⚠️ Mida d'icona establerta a %dpx, però limitada a %dpx per l'espai de pantalla.\\nLes icones es reduiran automàticament per cabre a la pantalla.\\nPer desbloquejar mides més grans sense reducció, activeu 'Desplaçament per desbordament' a Comportament.",
        "de": "⚠️ Symbolgröße auf %dpx eingestellt, aber durch den verfügbaren Bildschirmplatz auf %dpx begrenzt.\\nDie Symbole werden automatisch verkleinert, damit sie auf den Bildschirm passen.\\nUm größere Größen ohne Verkleinerung zu verwenden, aktivieren Sie 'Überlauf-Scrollen' im Bereich Verhalten.",
        "uk": "⚠️ Розмір піктограм установлено %d пікс., але обмежено до %d пікс. через місце на екрані.\\nПіктограми автоматично зменшуватимуться, щоб вміститися.\\nЩоб розблокувати більші розміри без зменшення, увімкніть «Прокручування при переповненні» в розділі «Поведінка».",
        "ru": "⚠️ Размер значков задан %d пикс., но ограничен до %d пикс. размером экрана.\nЗначки будут автоматически уменьшаться, чтобы поместиться на экране.\nЧтобы использовать большие размеры без уменьшения, включите «Прокрутку при переполнении» в разделе «Поведение»."
    },
    "⚠️ Limited to %dpx by screen space (auto-shrunk)": {
        "zh_CN": "⚠️ 受限于屏幕物理空间强制限制为 %dpx (自动缩小)",
        "it": "⚠️ Limitato a %dpx dallo spazio sullo schermo (rimpicciolito)",
        "es": "⚠️ Limitado a %dpx por el espacio en pantalla (auto-encogido)",
        "fr": "⚠️ Limité à %dpx par l'espace écran (rétrécissement auto)",
        "ca": "⚠️ Limitat a %dpx per l'espai de pantalla (reducció automàtica)",
        "de": "⚠️ Durch Bildschirmgröße auf %dpx begrenzt (automatisch verkleinert)",
        "uk": "⚠️ Обмежено до %d пікс. через місце на екрані (автозменшення)",
        "ru": "⚠️ Ограничено до %d пикс. размером экрана (автоуменьшение)"
    },
    "🔄 Refresh": {
        "zh_CN": "🔄 刷新",
        "it": "🔄 Aggiorna",
        "es": "🔄 Actualizar",
        "fr": "🔄 Actualiser",
        "ca": "🔄 Actualitza",
        "de": "🔄 Aktualisieren",
        "uk": "🔄 Оновити",
        "ru": "🔄 Обновить"
    },
    "Website": {
        "zh_CN": "官方网站",
        "it": "Sito web",
        "es": "Sitio web",
        "fr": "Site Web",
        "ca": "Lloc web",
        "de": "Webseite",
        "uk": "Вебсайт",
        "ru": "Веб-сайт"
    },
    "Discharging": {
        "zh_CN": "放电中",
        "it": "In scarica",
        "es": "Descargando",
        "fr": "En décharge",
        "ca": "Descarregant",
        "de": "Wird entladen",
        "uk": "Розряджається",
        "ru": "Разряжается"
    },
    "Not charging": {
        "zh_CN": "未充电",
        "it": "Non in carica",
        "es": "Sin cargar",
        "fr": "Ne charge pas",
        "ca": "No s'està carregant",
        "de": "Lädt nicht",
        "uk": "Не заряджається",
        "ru": "Не заряжается"
    },
    "Unknown": {
        "zh_CN": "未知",
        "it": "Sconosciuto",
        "es": "Desconocido",
        "fr": "Inconnu",
        "ca": "Desconegut",
        "de": "Unbekannt",
        "uk": "Невідомо",
        "ru": "Неизвестно"
    },
    "AC Power": {
        "zh_CN": "交流电源",
        "it": "Alimentazione CA",
        "es": "Corriente alterna",
        "fr": "Secteur",
        "ca": "Corrent altern",
        "de": "Netzbetrieb",
        "uk": "Живлення від мережі",
        "ru": "Питание от сети"
    },
    "Internet": {
        "zh_CN": "互联网",
        "it": "Internet",
        "es": "Internet",
        "fr": "Internet",
        "ca": "Internet",
        "de": "Internet",
        "uk": "Інтернет",
        "ru": "Интернет"
    },
    "Office": {
        "zh_CN": "办公与效率",
        "it": "Ufficio",
        "es": "Oficina",
        "fr": "Bureautique",
        "ca": "Oficina",
        "de": "Büro",
        "uk": "Офіс",
        "ru": "Офис"
    },
    "Media": {
        "zh_CN": "影音与创意",
        "it": "Multimedia",
        "es": "Multimedia",
        "fr": "Multimédia",
        "ca": "Multimèdia",
        "de": "Medien",
        "uk": "Мультимедіа",
        "ru": "Мультимедиа"
    },
    "Games": {
        "zh_CN": "游戏",
        "it": "Giochi",
        "es": "Juegos",
        "fr": "Jeux",
        "ca": "Jocs",
        "de": "Spiele",
        "uk": "Ігри",
        "ru": "Игры"
    },
    "Utilities": {
        "zh_CN": "实用工具",
        "it": "Utilità",
        "es": "Utilidades",
        "fr": "Utilitaires",
        "ca": "Utilitats",
        "de": "Dienstprogramme",
        "uk": "Утиліти",
        "ru": "Утилиты"
    },
    "Playing": {
        "zh_CN": "播放中",
        "it": "In riproduzione",
        "es": "Reproduciendo",
        "fr": "En lecture",
        "ca": "Reproduint",
        "de": "Wiedergabe",
        "uk": "Відтворюється",
        "ru": "Воспроизведение"
    },
    "Paused": {
        "zh_CN": "已暂停",
        "it": "In pausa",
        "es": "En pausa",
        "fr": "En pause",
        "ca": "En pausa",
        "de": "Pausiert",
        "uk": "Призупинено",
        "ru": "Пауза"
    },
    "Stopped": {
        "zh_CN": "已停止",
        "it": "Fermato",
        "es": "Detenido",
        "fr": "Arrêté",
        "ca": "Aturat",
        "de": "Gestoppt",
        "uk": "Зупинено",
        "ru": "Остановлено"
    },
    " (Requires KWin)": {
        "zh_CN": " (需要 KWin)",
        "it": " (Richiede KWin)",
        "es": " (Requiere KWin)",
        "fr": " (Nécessite KWin)",
        "ca": " (Requereix KWin)",
        "de": " (Erfordert KWin)",
        "uk": " (Потребує KWin)",
        "ru": " (требуется KWin)"
    },
    "°C (Celsius)": {
        "zh_CN": "°C (摄氏度)",
        "it": "°C (Celsius)",
        "es": "°C (Celsius)",
        "fr": "°C (Celsius)",
        "ca": "°C (Celsius)",
        "de": "°C (Celsius)",
        "uk": "°C (Цельсій)",
        "ru": "°C (Цельсий)"
    },
    "°F (Fahrenheit)": {
        "zh_CN": "°F (华氏度)",
        "it": "°F (Fahrenheit)",
        "es": "°F (Fahrenheit)",
        "fr": "°F (Fahrenheit)",
        "ca": "°F (Fahrenheit)",
        "de": "°F (Fahrenheit)",
        "uk": "°F (Фаренгейт)",
        "ru": "°F (Фаренгейт)"
    },
    "WayPlank is designed exclusively for Wayland sessions.": {
        "zh_CN": "WayPlank 专为 Wayland 桌面会话设计。",
        "it": "WayPlank è progettato esclusivamente per sessioni Wayland.",
        "es": "WayPlank está diseñado exclusivamente para sesiones Wayland.",
        "fr": "WayPlank est conçu exclusivement pour les sessions Wayland.",
        "ca": "El WayPlank està dissenyat exclusivament per a sessions Wayland.",
        "de": "WayPlank wurde ausschließlich für Wayland-Sitzungen entwickelt.",
        "uk": "WayPlank розроблено виключно для сеансів Wayland.",
        "ru": "WayPlank предназначен исключительно для сеансов Wayland."
    },
    "WayPlank - Unsupported Session": {
        "zh_CN": "WayPlank - 不支持的会话",
        "it": "WayPlank - Sessione non supportata",
        "es": "WayPlank - Sesión no compatible",
        "fr": "WayPlank - Session non prise en charge",
        "ca": "WayPlank - Sessió no compatible",
        "de": "WayPlank - Nicht unterstützte Sitzung",
        "uk": "WayPlank - Непідтримуваний сеанс",
        "ru": "WayPlank - неподдерживаемый сеанс"
    },
    "Theme:": {
        "zh_CN": "主题:",
        "it": "Tema:",
        "es": "Tema:",
        "fr": "Thème :",
        "ca": "Tema:",
        "de": "Theme:",
        "uk": "Тема:",
        "ru": "Тема:"
    },
    "Install Theme from Archive (.zip, .tar.gz, .theme)...": {
        "zh_CN": "从压缩包安装主题 (.zip, .tar.gz, .theme)...",
        "it": "Installa tema da archivio (.zip, .tar.gz, .theme)...",
        "es": "Instalar tema desde archivo (.zip, .tar.gz, .theme)...",
        "fr": "Installer un thème depuis une archive (.zip, .tar.gz, .theme)...",
        "ca": "Instal·la un tema des d'un arxiu (.zip, .tar.gz, .theme)...",
        "de": "Theme aus Archiv installieren (.zip, .tar.gz, .theme)...",
        "uk": "Встановити тему з архіву (.zip, .tar.gz, .theme)...",
        "ru": "Установить тему из архива (.zip, .tar.gz, .theme)..."
    },
    "Delete Selected User Theme": {
        "zh_CN": "删除所选的用户主题",
        "it": "Elimina il tema utente selezionato",
        "es": "Eliminar el tema de usuario seleccionado",
        "fr": "Supprimer le thème utilisateur sélectionné",
        "ca": "Suprimeix el tema d'usuari seleccionat",
        "de": "Ausgewähltes Benutzer-Theme löschen",
        "uk": "Видалити вибрану тему користувача",
        "ru": "Удалить выбранную пользовательскую тему"
    },
    "Position:": {
        "zh_CN": "屏幕位置:",
        "it": "Posizione:",
        "es": "Posición:",
        "fr": "Position :",
        "ca": "Posició:",
        "de": "Position:",
        "uk": "Розташування:",
        "ru": "Положение:"
    },
    "Left": {
        "zh_CN": "左侧",
        "it": "Sinistra",
        "es": "Izquierda",
        "fr": "Gauche",
        "ca": "Esquerra",
        "de": "Links",
        "uk": "Ліворуч",
        "ru": "Слева"
    },
    "Right": {
        "zh_CN": "右侧",
        "it": "Destra",
        "es": "Derecha",
        "fr": "Droite",
        "ca": "Dreta",
        "de": "Rechts",
        "uk": "Праворуч",
        "ru": "Справа"
    },
    "Top": {
        "zh_CN": "顶部",
        "it": "In alto",
        "es": "Arriba",
        "fr": "Haut",
        "ca": "A dalt",
        "de": "Oben",
        "uk": "Зверху",
        "ru": "Сверху"
    },
    "Bottom": {
        "zh_CN": "底部",
        "it": "In basso",
        "es": "Abajo",
        "fr": "Bas",
        "ca": "A baix",
        "de": "Unten",
        "uk": "Знизу",
        "ru": "Снизу"
    },
    "On Primary Display:": {
        "zh_CN": "在主显示器上显示:",
        "it": "Sullo schermo principale:",
        "es": "En la pantalla principal:",
        "fr": "Sur l'écran principal :",
        "ca": "A la pantalla principal:",
        "de": "Auf Hauptbildschirm:",
        "uk": "На основному дисплеї:",
        "ru": "На основном дисплее:"
    },
    "Automatically display the dock on the primary monitor; disable to choose a specific display": {
        "zh_CN": "自动在主显示器上显示停靠栏；关闭后可手动指定目标显示器",
        "it": "Mostra automaticamente il dock sul monitor principale; disattiva per scegliere uno schermo specifico",
        "es": "Mostrar automáticamente el dock en el monitor principal; desactivar para elegir una pantalla específica",
        "fr": "Afficher automatiquement le dock sur le moniteur principal ; désactiver pour choisir un écran spécifique",
        "ca": "Mostra automàticament el dock al monitor principal; desactiveu-ho per triar una pantalla específica",
        "de": "Dock automatisch auf dem Hauptbildschirm anzeigen; deaktivieren, um einen bestimmten Bildschirm auszuwählen",
        "uk": "Автоматично показувати док на основному моніторі; вимкніть, щоб вибрати певний дисплей",
        "ru": "Автоматически показывать док на основном мониторе; отключите, чтобы выбрать конкретный дисплей"
    },
    "Alignment:": {
        "zh_CN": "停靠对齐:",
        "it": "Allineamento:",
        "es": "Alineación:",
        "fr": "Alignement :",
        "ca": "Alineació:",
        "de": "Ausrichtung:",
        "uk": "Вирівнювання:",
        "ru": "Выравнивание:"
    },
    "Fill": {
        "zh_CN": "填充 (面板模式)",
        "it": "Riempi",
        "es": "Rellenar",
        "fr": "Remplir",
        "ca": "Omple",
        "de": "Ausfüllen",
        "uk": "Заповнити",
        "ru": "Заполнение"
    },
    "Start": {
        "zh_CN": "起始端",
        "it": "Inizio",
        "es": "Inicio",
        "fr": "Début",
        "ca": "Inici",
        "de": "Anfang",
        "uk": "На початку",
        "ru": "Начало"
    },
    "End": {
        "zh_CN": "末端",
        "it": "Fine",
        "es": "Fin",
        "fr": "Fin",
        "ca": "Final",
        "de": "Ende",
        "uk": "У кінці",
        "ru": "Конец"
    },
    "Center": {
        "zh_CN": "居中",
        "it": "Centro",
        "es": "Centro",
        "fr": "Centre",
        "ca": "Centre",
        "de": "Zentriert",
        "uk": "По центру",
        "ru": "Центр"
    },
    "Offset in percent from the center of the screen-edge": {
        "zh_CN": "相对于屏幕边缘中心位置的偏移百分比",
        "it": "Scostamento percentuale rispetto al centro del bordo dello schermo",
        "es": "Desplazamiento en porcentaje desde el centro del borde de la pantalla",
        "fr": "Décalage en pourcentage par rapport au centre du bord de l'écran",
        "ca": "Desplaçament en percentatge des del centre de la vora de la pantalla",
        "de": "Versatz in Prozent von der Mitte des Bildschirmrands",
        "uk": "Зміщення у відсотках від центру краю екрана",
        "ru": "Смещение в процентах от центра края экрана"
    },
    "Icon Alignment:": {
        "zh_CN": "图标对齐:",
        "it": "Allineamento icone:",
        "es": "Alineación de iconos:",
        "fr": "Alignement des icônes :",
        "ca": "Alineació de les icones:",
        "de": "Symbolausrichtung:",
        "uk": "Вирівнювання піктограм:",
        "ru": "Выравнивание значков:"
    },
    "Icon Size:": {
        "zh_CN": "图标大小:",
        "it": "Dimensione icone:",
        "es": "Tamaño de iconos:",
        "fr": "Taille des icônes :",
        "ca": "Mida de les icones:",
        "de": "Symbolgröße:",
        "uk": "Розмір піктограм:",
        "ru": "Размер значков:"
    },
    "Preferred dock item size in pixels (24px to 128px); when screen space is full, items auto-shrink unless Scroll on Overflow is enabled": {
        "zh_CN": "首选停靠栏图标像素尺寸 (24px 至 128px)；当屏幕空间满载时，除非启用了“超限平滑翻页”，否则图标将自动缩小",
        "it": "Dimensione preferita delle icone in pixel (da 24px a 128px); a schermo pieno le icone si rimpiccioliscono automaticamente a meno che 'Scorrimento per overflow' non sia attivo",
        "es": "Tamaño preferido de los iconos en píxeles (24px a 128px); cuando la pantalla se llena, se encogen automáticamente salvo que 'Desplazamiento por desbordamiento' esté activo",
        "fr": "Taille préférée des icônes en pixels (24px à 128px) ; lorsque l'écran est plein, les éléments rétrécissent automatiquement sauf si le défilement par débordement est activé",
        "ca": "Mida preferida de les icones en píxels (24px a 128px); quan l'espai s'omple, les icones s'encongeixen automàticament tret que s'activi el desplaçament per desbordament",
        "de": "Bevorzugte Symbolgröße in Pixeln (24px bis 128px); bei Platzmangel werden Symbole automatisch verkleinert, sofern 'Überlauf-Scrollen' nicht aktiviert ist",
        "uk": "Бажаний розмір піктограм у пікселях (від 24 до 128 пікс.); при заповненні екрана елементи автозменшуються, якщо не ввімкнено «Прокручування при переповненні»",
        "ru": "Желаемый размер элементов дока в пикселях (от 24 до 128 пикс.); если место на экране закончилось, элементы автоматически уменьшаются, если не включена «Прокрутка при переполнении»"
    },
    "Adjust dock item size in pixels (24px to 128px)": {
        "zh_CN": "以像素为单位调节停靠栏图标大小 (24px 至 128px)",
        "it": "Regola la dimensione delle icone del dock in pixel (da 24px a 128px)",
        "es": "Ajustar el tamaño de los iconos del dock en píxeles (24px a 128px)",
        "fr": "Ajuster la taille des icônes du dock en pixels (24px à 128px)",
        "ca": "Ajusta la mida de les icones del dock en píxels (24px a 128px)",
        "de": "Größe der Dock-Symbole in Pixeln anpassen (24px bis 128px)",
        "uk": "Налаштувати розмір піктограм дока в пікселях (від 24 до 128 пікс.)",
        "ru": "Размер элементов дока в пикселях (от 24 до 128 пикс.)"
    },
    "Adjust dock item size in pixels; turning red indicates the screen capacity is exceeded and icons are auto-shrunk": {
        "zh_CN": "调节图标像素尺寸；滑块变红表示已超出当前屏幕物理容纳上限，图标正在自动缩小",
        "it": "Regola la dimensione delle icone in pixel; il colore rosso indica che la capienza dello schermo è superata e le icone sono rimpicciolite automaticamente",
        "es": "Ajustar el tamaño de los iconos en píxeles; si se vuelve rojo indica que se superó la capacidad de la pantalla y los iconos se encogen automáticamente",
        "fr": "Ajuster la taille des icônes en pixels ; le passage au rouge indique que la capacité de l'écran est dépassée et que les icônes sont réduites automatiquement",
        "ca": "Ajusta la mida de les icones en píxels; el color vermell indica que s'ha superat la capacitat de la pantalla i les icones s'han reduït automàticament",
        "de": "Symbolgröße in Pixeln anpassen; eine rote Färbung zeigt an, dass die Bildschirmkapazität überschritten ist und Symbole automatisch verkleinert werden",
        "uk": "Налаштувати розмір піктограм у пікселях; червоний колір означає перевищення місткості екрана й автоматичне зменшення піктограм",
        "ru": "Размер элементов дока в пикселях; красный цвет означает, что место на экране превышено и значки автоматически уменьшены"
    },
    "Dynamic indicator of screen space capacity and auto-shrink status": {
        "zh_CN": "屏幕空间容纳上限与自动缩放状态的实时动态指示器",
        "it": "Indicatore dinamico della capienza dello schermo e dello stato di rimpicciolimento automatico",
        "es": "Indicador dinámico de la capacidad de espacio en pantalla y estado de reducción automática",
        "fr": "Indicateur dynamique de la capacité d'espace écran et de l'état de réduction automatique",
        "ca": "Indicador dinàmic de la capacitat d'espai de pantalla i de l'estat de reducció automàtica",
        "de": "Dynamische Anzeige der Bildschirmkapazität und des Status der automatischen Verkleinerung",
        "uk": "Динамічний індикатор місткості екранного простору та стану автозменшення",
        "ru": "Динамический индикатор заполнения экрана и состояния автоуменьшения"
    },
    "Icon Zoom:": {
        "zh_CN": "图标缩放:",
        "it": "Ingrandimento icone:",
        "es": "Zoom de iconos:",
        "fr": "Zoom des icônes :",
        "ca": "Zoom de les icones:",
        "de": "Symbol-Vergrößerung:",
        "uk": "Збільшення піктограм:",
        "ru": "Увеличение значков:"
    },
    "Smoothly magnify icons under the mouse cursor": {
        "zh_CN": "平滑放大鼠标指针悬停处的停靠栏图标",
        "it": "Ingrandisce fluidamente le icone sotto il cursore del mouse",
        "es": "Ampliar suavemente los iconos bajo el cursor del ratón",
        "fr": "Agrandir fluidement les icônes sous le curseur de la souris",
        "ca": "Amplia suaument les icones sota el cursor del ratolí",
        "de": "Symbole unter dem Mauszeiger sanft vergrößern",
        "uk": "Плавно збільшувати піктограми під курсором миші",
        "ru": "Плавно увеличивать значки под курсором мыши"
    },
    "Appearance": {
        "zh_CN": "外观",
        "it": "Aspetto",
        "es": "Apariencia",
        "fr": "Apparence",
        "ca": "Aparença",
        "de": "Darstellung",
        "uk": "Вигляд",
        "ru": "Внешний вид"
    },
    "Hide Dock:": {
        "zh_CN": "隐藏停靠栏:",
        "it": "Nascondi dock:",
        "es": "Ocultar dock:",
        "fr": "Masquer le dock :",
        "ca": "Amaga el dock:",
        "de": "Dock ausblenden:",
        "uk": "Приховувати док:",
        "ru": "Скрывать док:"
    },
    "Enable automatic dock hiding according to the selected Hide Mode; when disabled, the dock remains permanently visible": {
        "zh_CN": "根据所选隐藏模式开启停靠栏自动隐藏；关闭后停靠栏将始终保持常驻可见",
        "it": "Abilita la scomparsa automatica del dock secondo la modalità selezionata; se disattivato, il dock rimane sempre visibile",
        "es": "Activar el ocultamiento automático según el modo seleccionado; si se desactiva, el dock permanece siempre visible",
        "fr": "Activer le masquage automatique du dock selon le mode sélectionné ; lorsqu'il est désactivé, le dock reste visible en permanence",
        "ca": "Activa l'ocultació automàtica del dock segons el mode seleccionat; si es desactiva, el dock roman sempre visible",
        "de": "Automatisches Ausblenden des Docks gemäß dem gewählten Modus aktivieren; wenn deaktiviert, bleibt das Dock dauerhaft sichtbar",
        "uk": "Увімкнути автоматичне приховування дока відповідно до вибраного режиму; якщо вимкнено, док залишається постійно видимим",
        "ru": "Включить автоматическое скрытие дока согласно выбранному режиму скрытия; если отключено, док всегда виден"
    },
    "Hide Mode:": {
        "zh_CN": "隐藏模式:",
        "it": "Modalità di scomparsa:",
        "es": "Modo de ocultación:",
        "fr": "Mode de masquage :",
        "ca": "Mode d'ocultació:",
        "de": "Ausblendmodus:",
        "uk": "Режим приховування:",
        "ru": "Режим скрытия:"
    },
    "Intellihide": {
        "zh_CN": "智能隐藏 (避让当前应用)",
        "it": "Scomparsa intelligente (Intellihide)",
        "es": "Ocultación inteligente (Intellihide)",
        "fr": "Masquage intelligent (Intellihide)",
        "ca": "Ocultació intel·ligent (Intellihide)",
        "de": "Intelligentes Ausblenden (Intellihide)",
        "uk": "Розумне приховування (Intellihide)",
        "ru": "Умное скрытие"
    },
    "Autohide": {
        "zh_CN": "自动隐藏 (总是隐藏)",
        "it": "Scomparsa automatica (Autohide)",
        "es": "Ocultación automática (Autohide)",
        "fr": "Masquage automatique (Autohide)",
        "ca": "Ocultació automàtica (Autohide)",
        "de": "Automatisch ausblenden (Autohide)",
        "uk": "Автоматичне приховування (Autohide)",
        "ru": "Автоскрытие"
    },
    "Dodge maximized window": {
        "zh_CN": "避让最大化窗口",
        "it": "Schiva finestra massimizzata",
        "es": "Esquivar ventana maximizada",
        "fr": "Esquiver la fenêtre maximisée",
        "ca": "Esquiva la finestra maximitzada",
        "de": "Maximiertem Fenster ausweichen",
        "uk": "Уникати максимізованого вікна",
        "ru": "Уклоняться от развёрнутого окна"
    },
    "Window Dodge": {
        "zh_CN": "避让任何重叠窗口",
        "it": "Schiva finestre",
        "es": "Esquivar ventanas",
        "fr": "Esquiver les fenêtres",
        "ca": "Esquiva les finestres",
        "de": "Fenstern ausweichen",
        "uk": "Уникати вікон",
        "ru": "Уклонение от окон"
    },
    "Dodge active window": {
        "zh_CN": "避让活动焦点窗口",
        "it": "Schiva finestra attiva",
        "es": "Esquivar ventana activa",
        "fr": "Esquiver la fenêtre active",
        "ca": "Esquiva la finestra activa",
        "de": "Aktivem Fenster ausweichen",
        "uk": "Уникати активного вікна",
        "ru": "Уклоняться от активного окна"
    },
    "Hide Delay (ms):": {
        "zh_CN": "隐藏延迟 (毫秒):",
        "it": "Ritardo scomparsa (ms):",
        "es": "Retardo al ocultar (ms):",
        "fr": "Délai de masquage (ms) :",
        "ca": "Retard d'ocultació (ms):",
        "de": "Ausblendverzögerung (ms):",
        "uk": "Затримка приховування (мс):",
        "ru": "Задержка скрытия (мс):"
    },
    "Delay in ms before hiding the dock": {
        "zh_CN": "停靠栏隐藏前的等待延迟时间 (毫秒)",
        "it": "Ritardo in millisecondi prima di nascondere il dock",
        "es": "Retardo en milisegundos antes de ocultar el dock",
        "fr": "Délai en millisecondes avant de masquer le dock",
        "ca": "Retard en mil·lisegons abans d'amagar el dock",
        "de": "Verzögerung in ms vor dem Ausblenden des Docks",
        "uk": "Затримка в мс перед приховуванням дока",
        "ru": "Задержка в мс перед скрытием дока"
    },
    "Unhide Delay (ms):": {
        "zh_CN": "唤出延迟 (毫秒):",
        "it": "Ritardo comparsa (ms):",
        "es": "Retardo al mostrar (ms):",
        "fr": "Délai d'apparition (ms) :",
        "ca": "Retard d'aparició (ms):",
        "de": "Einblendverzögerung (ms):",
        "uk": "Затримка показу (мс):",
        "ru": "Задержка показа (мс):"
    },
    "Delay in ms before showing the dock": {
        "zh_CN": "停靠栏重新显示前的等待延迟时间 (毫秒)",
        "it": "Ritardo in millisecondi prima di mostrare il dock",
        "es": "Retardo en milisegundos antes de mostrar el dock",
        "fr": "Délai en millisecondes avant d'afficher le dock",
        "ca": "Retard en mil·lisegons abans de mostrar el dock",
        "de": "Verzögerung in ms vor dem Einblenden des Docks",
        "uk": "Затримка в мс перед показом дока",
        "ru": "Задержка в мс перед показом дока"
    },
    "Pressure Reveal:": {
        "zh_CN": "边缘触压唤出:",
        "it": "Comparsa a pressione:",
        "es": "Revelado por presión:",
        "fr": "Apparition par pression :",
        "ca": "Revelació per pressió:",
        "de": "Bei Randberührung einblenden:",
        "uk": "Показ при натисканні краю:",
        "ru": "Показ по нажиму:"
    },
    "Item Management": {
        "zh_CN": "图标与项目管理",
        "it": "Gestione elementi",
        "es": "Gestión de elementos",
        "fr": "Gestion des éléments",
        "ca": "Gestió d'elements",
        "de": "Elementverwaltung",
        "uk": "Керування елементами",
        "ru": "Управление элементами"
    },
    "Show Unpinned:": {
        "zh_CN": "显示未固定应用:",
        "it": "Mostra non fissate:",
        "es": "Mostrar no ancladas:",
        "fr": "Afficher les non-épinglées :",
        "ca": "Mostra les no ancorades:",
        "de": "Nicht angeheftete anzeigen:",
        "uk": "Показувати незакріплені:",
        "ru": "Показывать незакреплённые:"
    },
    "Display running applications on the dock even if they are not pinned": {
        "zh_CN": "在停靠栏上显示正在运行的未固定应用程序",
        "it": "Mostra sul dock le applicazioni in esecuzione anche se non sono fissate",
        "es": "Mostrar en el dock las aplicaciones en ejecución aunque no estén ancladas",
        "fr": "Afficher sur le dock les applications en cours d'exécution même si elles ne sont pas épinglées",
        "ca": "Mostra les aplicacions en execució al dock encara que no estiguin ancorades",
        "de": "Laufende Anwendungen im Dock anzeigen, auch wenn sie nicht angeheftet sind",
        "uk": "Показувати запущені програми на доці, навіть якщо вони не закріплені",
        "ru": "Показывать в доке запущенные приложения, даже если они не закреплены"
    },
    "Lock Icons:": {
        "zh_CN": "锁定图标:",
        "it": "Blocca icone:",
        "es": "Bloquear iconos:",
        "fr": "Verrouiller les icônes :",
        "ca": "Bloca les icones:",
        "de": "Symbole sperren:",
        "uk": "Заблокувати піктограми:",
        "ru": "Заблокировать значки:"
    },
    "Lock dock icons in place to prevent accidental dragging, reordering, or removal": {
        "zh_CN": "将停靠栏图标锁定在当前位置，防止误拖拽、重排或移除",
        "it": "Blocca le icone del dock in posizione per evitare trascinamenti, riordini o rimozioni accidentali",
        "es": "Bloquear los iconos del dock para evitar arrastrarlos, reordenarlos o eliminarlos accidentalmente",
        "fr": "Verrouiller les icônes du dock pour empêcher tout déplacement, réorganisation ou suppression accidentels",
        "ca": "Bloca les icones del dock per evitar arrossegaments, reordenacions o eliminacions accidentals",
        "de": "Dock-Symbole fixieren, um versehentliches Ziehen, Neuordnen oder Entfernen zu verhindern",
        "uk": "Зафіксувати піктограми дока, щоб запобігти випадковому перетягуванню, переміщенню чи вилученню",
        "ru": "Закрепить значки дока на месте, чтобы избежать случайного перетаскивания, перемещения или удаления"
    },
    "Workspace Only:": {
        "zh_CN": "仅限当前工作区:",
        "it": "Solo spazio di lavoro:",
        "es": "Solo área de trabajo:",
        "fr": "Espace de travail uniquement :",
        "ca": "Només l'àrea de treball:",
        "de": "Nur aktueller Arbeitsbereich:",
        "uk": "Лише робочий простір:",
        "ru": "Только текущий рабочий стол:"
    },
    "Scroll on Overflow:": {
        "zh_CN": "超限平滑翻页:",
        "it": "Scorrimento per overflow:",
        "es": "Desplazamiento por desbordamiento:",
        "fr": "Défilement par débordement :",
        "ca": "Desplaçament per desbordament:",
        "de": "Überlauf-Scrollen:",
        "uk": "Прокручування при переповненні:",
        "ru": "Прокрутка при переполнении:"
    },
    "Smoothly scroll items with mouse wheel when dock exceeds screen space, preserving full icon size instead of auto-shrinking icons": {
        "zh_CN": "当停靠栏超出屏幕空间时使用鼠标滚轮平滑滚动浏览图标，完整保留图标原始大小而不自动缩小",
        "it": "Scorri fluidamente gli elementi con la rotellina del mouse quando il dock supera lo spazio dello schermo, mantenendo la dimensione intera delle icone invece di rimpicciolirle",
        "es": "Desplazar suavemente los elementos con la rueda del ratón cuando el dock supere el espacio en pantalla, conservando el tamaño completo de los iconos",
        "fr": "Faire défiler fluidement les éléments avec la molette lorsque le dock dépasse l'écran, en conservant la taille complète des icônes",
        "ca": "Desplaça suaument els elements amb la roda del ratolí quan el dock superi l'espai de pantalla, conservant la mida completa de les icones",
        "de": "Elemente bei Platzmangel sanft mit dem Mausrad scrollen und die volle Symbolgröße beibehalten, statt Symbole automatisch zu verkleinern",
        "uk": "Плавно прокручувати елементи колесом миші, коли док перевищує розмір екрана, зберігаючи повний розмір піктограм замість автозменшення",
        "ru": "Плавная прокрутка элементов колёсиком мыши, когда док не помещается на экране, с сохранением полного размера значков вместо их автоуменьшения"
    },
    "Start on Login:": {
        "zh_CN": "开机自动启动:",
        "it": "Avvia all'accesso:",
        "es": "Iniciar con la sesión:",
        "fr": "Démarrer à la connexion :",
        "ca": "Inicia a l'entrada:",
        "de": "Bei Anmeldung starten:",
        "uk": "Запускати під час входу:",
        "ru": "Запускать при входе:"
    },
    "Automatically launch WayPlank when logging into your desktop session": {
        "zh_CN": "登录桌面会话时自动启动 WayPlank",
        "it": "Avvia automaticamente WayPlank all'accesso nella sessione desktop",
        "es": "Iniciar automáticamente WayPlank al entrar en la sesión de escritorio",
        "fr": "Lancer automatiquement WayPlank lors de la connexion à votre session de bureau",
        "ca": "Inicia automàticament el WayPlank en entrar a la sessió d'escriptori",
        "de": "WayPlank beim Anmelden an der Desktop-Sitzung automatisch starten",
        "uk": "Автоматично запускати WayPlank під час входу до сеансу стільниці",
        "ru": "Автоматически запускать WayPlank при входе в сеанс рабочего стола"
    },
    "Categorize Items:": {
        "zh_CN": "分类整理项目:",
        "it": "Categorizza elementi:",
        "es": "Categorizar elementos:",
        "fr": "Catégoriser les éléments :",
        "ca": "Categoritza els elements:",
        "de": "Elemente kategorisieren:",
        "uk": "Категоризувати елементи:",
        "ru": "Группировать по категориям:"
    },
    "Group dock items into Folders, Pinned Apps, Docklets, and Running Apps with dynamic separators": {
        "zh_CN": "使用动态分隔线将停靠栏项目自动归类为文件夹、固定应用、插件与运行中应用",
        "it": "Raggruppa gli elementi del dock in Cartelle, App fissate, Docklet e App in esecuzione con separatori dinamici",
        "es": "Agrupar los elementos del dock en Carpetas, Apps fijadas, Docklets y Apps en ejecución con separadores dinámicos",
        "fr": "Regrouper les éléments du dock en Dossiers, Applications épinglées, Docklets et Applications en cours avec des séparateurs dynamiques",
        "ca": "Agrupa els elements del dock en Carpetes, Aplicacions ancorades, Docklets i Aplicacions en execució amb separadors dinàmics",
        "de": "Dock-Elemente mit dynamischen Trennlinien in Ordner, Angeheftete Apps, Docklets und Laufende Apps gruppieren",
        "uk": "Групувати елементи дока в Теки, Закріплені програми, Докліти та Запущені програми за допомогою динамічних роздільників",
        "ru": "Группировать элементы дока в папки, закреплённые приложения, доклеты и запущенные приложения с динамическими разделителями"
    },
    "One-shot reorder: arrange dock items by Folders, Docklets, and Applications without enabling rigid categories or extra separators": {
        "zh_CN": "一键重排：按文件夹、插件和应用程序顺序整理停靠栏图标，无需启用严格分类限制或额外分隔线",
        "it": "Riordino istantaneo: disponi gli elementi del dock per Cartelle, Docklet e Applicazioni senza attivare categorie rigide o separatori extra",
        "es": "Reordenación rápida: organizar los elementos por Carpetas, Docklets y Aplicaciones sin activar categorías rígidas ni separadores adicionales",
        "fr": "Réorganisation instantanée : trier les éléments par Dossiers, Docklets et Applications sans activer de catégories rigides ni de séparateurs supplémentaires",
        "ca": "Reordenació immediata: ordena els elements per Carpetes, Docklets i Aplicacions sense activar categories rígides ni separadors addicionals",
        "de": "Einmalig neu ordnen: Elemente nach Ordnern, Docklets und Anwendungen sortieren, ohne feste Kategorien oder zusätzliche Trennlinien zu aktivieren",
        "uk": "Одноразове впорядкування: розташувати елементи за Теками, Доклітами та Програмами без жорстких категорій чи додаткових роздільників",
        "ru": "Однократная сортировка: упорядочить элементы дока по папкам, доклетам и приложениям без жёстких категорий и дополнительных разделителей"
    },
    "Align by Type": {
        "zh_CN": "按类型对齐",
        "it": "Allinea per tipo",
        "es": "Alinear por tipo",
        "fr": "Aligner par type",
        "ca": "Alinea per tipus",
        "de": "Nach Typ ordnen",
        "uk": "Вирівняти за типом",
        "ru": "Выровнять по типу"
    },
    "Docklet Accordion:": {
        "zh_CN": "插件折叠手风琴:",
        "it": "Fisarmonica docklet:",
        "es": "Acordeón de docklets:",
        "fr": "Accordéon des docklets :",
        "ca": "Acordió de docklets:",
        "de": "Docklet-Akkordeon:",
        "uk": "Акордеон доклітів:"
    },
    "Collapse docklets in-line showing only the first item; expand on hover": {
        "zh_CN": "将插件栏内联折叠为仅显示主图标；鼠标悬停时平滑展开",
        "it": "Comprimi i docklet in linea mostrando solo il primo elemento; espandi al passaggio del mouse",
        "es": "Contraer los docklets en línea mostrando solo el primer elemento; expandir al pasar el ratón",
        "fr": "Réduire les docklets en ligne en n'affichant que le premier élément ; développer au survol",
        "ca": "Replega els docklets en línia mostrant només el primer element; desplega en passar-hi el ratolí",
        "de": "Docklets in einer Reihe einklappen und nur das erste Element anzeigen; beim Überfahren mit der Maus ausklappen",
        "uk": "Згортати докліти в рядок, показуючи лише перший елемент; розгортати при наведенні курсора"
    },
    "Click to Expand:": {
        "zh_CN": "点击展开:",
        "it": "Clic per espandere:",
        "es": "Clic para expandir:",
        "fr": "Cliquer pour développer :",
        "ca": "Clic per desplegar:",
        "de": "Klicken zum Ausklappen:",
        "uk": "Клацніть для розгортання:"
    },
    "Expand docklets only when clicking the Master Preferences icon instead of on hover": {
        "zh_CN": "仅在左键点击主首选项图标时展开折叠的插件，而非鼠标悬停时展开",
        "it": "Espandi i docklet solo facendo clic sull'icona principale delle Preferenze invece che al passaggio del mouse",
        "es": "Expandir los docklets solo al hacer clic en el icono maestro de Preferencias en lugar de al pasar el ratón",
        "fr": "Développer les docklets uniquement en cliquant sur l'icône principale des Préférences plutôt qu'au survol",
        "ca": "Desplega els docklets només en fer clic a la icona principal de Preferències en lloc de passar-hi el ratolí",
        "de": "Docklets erst beim Klicken auf das Haupteinstellungssymbol statt beim Überfahren mit der Maus ausklappen",
        "uk": "Розгортати докліти лише після клацання головної піктограми параметрів, а не при наведенні курсора"
    },
    "Collapse Delay:": {
        "zh_CN": "折叠收回延迟:",
        "it": "Ritardo chiusura:",
        "es": "Retardo al contraer:",
        "fr": "Délai de réduction :",
        "ca": "Retard de replegament:",
        "de": "Einklappverzögerung:",
        "uk": "Затримка згортання:",
        "ru": "Задержка сворачивания:"
    },
    "Delay before collapsing docklets accordion back to master icon": {
        "zh_CN": "将插件手风琴折叠收回至主图标前的等待延迟时间",
        "it": "Ritardo prima di richiudere la fisarmonica dei docklet sull'icona principale",
        "es": "Retardo antes de volver a contraer el acordeón de docklets en el icono maestro",
        "fr": "Délai avant de replier l'accordéon des docklets vers l'icône principale",
        "ca": "Retard abans de tornar a replegar l'acordió de docklets a la icona principal",
        "de": "Verzögerung vor dem Einklappen des Docklet-Akkordeons zurück zum Hauptsymbol",
        "uk": "Затримка перед згортанням акордеона доклітів назад до головної піктограми"
    },
    "Behaviour": {
        "zh_CN": "行为",
        "it": "Comportamento",
        "es": "Comportamiento",
        "fr": "Comportement",
        "ca": "Comportament",
        "de": "Verhalten",
        "uk": "Поведінка",
        "ru": "Поведение"
    },
    "Window Management": {
        "zh_CN": "窗口管理",
        "it": "Gestione finestre",
        "es": "Gestión de ventanas",
        "fr": "Gestion des fenêtres",
        "ca": "Gestió de finestres",
        "de": "Fensterverwaltung",
        "uk": "Керування вікнами",
        "ru": "Управление окнами"
    },
    "Click Behavior:": {
        "zh_CN": "点击行为:",
        "it": "Comportamento al clic:",
        "es": "Comportamiento al hacer clic:",
        "fr": "Comportement au clic :",
        "ca": "Comportament en fer clic:",
        "de": "Klickverhalten:",
        "uk": "Поведінка при клацанні:",
        "ru": "Действие при щелчке:"
    },
    "How clicking a running application icon interacts with its windows": {
        "zh_CN": "点击正在运行的应用程序图标时如何与其打开的窗口进行交互",
        "it": "Come il clic sull'icona di un'applicazione in esecuzione interagisce con le sue finestre",
        "es": "Cómo interactúa con sus ventanas el clic sobre el icono de una aplicación en ejecución",
        "fr": "Comment le clic sur l'icône d'une application en cours d'exécution interagit avec ses fenêtres",
        "ca": "Com interactua amb les seves finestres el fet de clicar la icona d'una aplicació en execució",
        "de": "Wie das Klicken auf das Symbol einer laufenden Anwendung mit deren Fenstern interagiert",
        "uk": "Як клацання піктограми запущеної програми взаємодіє з її вікнами",
        "ru": "Как щелчок по значку запущенного приложения влияет на его окна"
    },
    "Smart: Focus, toggle or cycle windows": {
        "zh_CN": "智能模式：激活焦点、最小化切换或循环切换窗口",
        "it": "Intelligente: attiva, minimizza o scorri le finestre",
        "es": "Inteligente: enfocar, alternar o recorrer ventanas",
        "fr": "Intelligent : cibler, basculer ou faire défiler les fenêtres",
        "ca": "Intel·ligent: enfoca, commuta o recorre les finestres",
        "de": "Intelligent: Fenster fokussieren, umschalten oder durchwechseln",
        "uk": "Розумний: фокус, згортання або перемикання вікон по колу",
        "ru": "Умное: фокус, переключение или перебор окон"
    },
    "Focus: Raise active window to front": {
        "zh_CN": "聚焦模式：始终将活动窗口提升至最前端",
        "it": "Primo piano: porta la finestra attiva in primo piano",
        "es": "Enfocar: traer la ventana activa al frente",
        "fr": "Focus : amener la fenêtre active au premier plan",
        "ca": "Enfocament: porta la finestra activa a primer pla",
        "de": "Fokus: Aktives Fenster in den Vordergrund bringen",
        "uk": "Фокус: виводити активне вікно на передній план",
        "ru": "Фокус: вывести активное окно на передний план"
    },
    "Cycle: Step through open windows": {
        "zh_CN": "循环模式：依次遍历切换已打开的窗口",
        "it": "Ciclico: passa in rassegna le finestre aperte",
        "es": "Ciclo: recorrer las ventanas abiertas paso a paso",
        "fr": "Cycle : parcourir les fenêtres ouvertes",
        "ca": "Cicle: recorre les finestres obertes pas a pas",
        "de": "Zyklisch: Offene Fenster nacheinander durchschalten",
        "uk": "Цикл: послідовний перехід між відкритими вікнами",
        "ru": "Перебор: переключение между открытыми окнами"
    },
    "Window Preview Cards:": {
        "zh_CN": "窗口预览卡片:",
        "it": "Schede anteprima finestre:",
        "es": "Tarjetas de vista previa:",
        "fr": "Cartes d'aperçu des fenêtres :",
        "ca": "Targetes de previsualització:",
        "de": "Fenster-Vorschaukarten:",
        "uk": "Картки перегляду вікон:",
        "ru": "Карточки предпросмотра окон:"
    },
    "Display floating visual preview cards when interacting with applications that have multiple open windows": {
        "zh_CN": "与拥有多个打开窗口的应用程序交互时显示浮动视觉预览卡片",
        "it": "Mostra schede di anteprima visiva fluttuanti quando interagisci con applicazioni che hanno più finestre aperte",
        "es": "Mostrar tarjetas flotantes de vista previa al interactuar con aplicaciones que tienen varias ventanas abiertas",
        "fr": "Afficher des cartes d'aperçu visuel flottantes lors de l'interaction avec des applications ayant plusieurs fenêtres ouvertes",
        "ca": "Mostra targetes flotants de previsualització en interactuar amb aplicacions que tenen diverses finestres obertes",
        "de": "Schwebende Vorschaukarten anzeigen, wenn mit Anwendungen interagiert wird, die mehrere offene Fenster haben",
        "uk": "Показувати спливні картки візуального перегляду під час взаємодії з програмами, що мають кілька відкритих вікон",
        "ru": "Показывать всплывающие карточки предпросмотра при работе с приложениями, у которых открыто несколько окон"
    },
    "Restore Minimized:": {
        "zh_CN": "恢复最小化窗口:",
        "it": "Ripristina minimizzate:",
        "es": "Restaurar minimizadas:",
        "fr": "Restaurer les fenêtres réduites :",
        "ca": "Restaura les minimitzades:",
        "de": "Minimierte wiederherstellen:",
        "uk": "Відновлювати згорнуті:",
        "ru": "Восстанавливать свёрнутые:"
    },
    "Restore and unminimize windows when clicking their dock icon": {
        "zh_CN": "点击停靠栏图标时自动恢复并展开已最小化的窗口",
        "it": "Ripristina e de-minimizza le finestre facendo clic sulla relativa icona nel dock",
        "es": "Restaurar y desminimizar las ventanas al hacer clic en su icono del dock",
        "fr": "Restaurer les fenêtres réduites en cliquant sur leur icône dans le dock",
        "ca": "Restaura i desminimitza les finestres en fer clic a la seva icona del dock",
        "de": "Minimierte Fenster beim Klicken auf ihr Dock-Symbol wiederherstellen",
        "uk": "Відновлювати та розгортати згорнуті вікна при клацанні їхньої піктограми в доці",
        "ru": "Восстанавливать свёрнутые окна при щелчке по значку в доке"
    },
    "Indicators": {
        "zh_CN": "运行指示器",
        "it": "Indicatori",
        "es": "Indicadores",
        "fr": "Indicateurs",
        "ca": "Indicadors",
        "de": "Indikatoren",
        "uk": "Індикатори",
        "ru": "Индикаторы"
    },
    "Show Running:": {
        "zh_CN": "显示运行指示点:",
        "it": "Mostra in esecuzione:",
        "es": "Mostrar en ejecución:",
        "fr": "Afficher les applications actives :",
        "ca": "Mostra en execució:",
        "de": "Laufende anzeigen:",
        "uk": "Показувати запущені:",
        "ru": "Показывать запущенные:"
    },
    "Display indicator dots beneath icons for actively running applications": {
        "zh_CN": "在正在运行的应用程序图标下方显示状态指示圆点",
        "it": "Mostra i pallini indicatori sotto le icone delle applicazioni attive in esecuzione",
        "es": "Mostrar puntos indicadores debajo de los iconos de las aplicaciones en ejecución",
        "fr": "Afficher des points indicateurs sous les icônes des applications en cours d'exécution",
        "ca": "Mostra punts indicadors sota les icones de les aplicacions en execució",
        "de": "Indikatorpunkte unter Symbolen aktiv laufender Anwendungen anzeigen",
        "uk": "Показувати точки-індикатори під піктограмами активно запущених програм",
        "ru": "Показывать точки-индикаторы под значками запущенных приложений"
    },
    "Show Attention:": {
        "zh_CN": "显示注意提醒:",
        "it": "Mostra richieste di attenzione:",
        "es": "Mostrar atención requerida:",
        "fr": "Afficher les demandes d'attention :",
        "ca": "Mostra les demandes d'atenció:",
        "de": "Aufmerksamkeit anzeigen:",
        "uk": "Показувати запити уваги:",
        "ru": "Показывать внимание:"
    },
    "Highlight or animate indicator dots when an application requests user attention": {
        "zh_CN": "当应用程序请求用户注意时高亮或动画闪烁指示圆点",
        "it": "Evidenzia o anima i pallini indicatori quando un'applicazione richiede l'attenzione dell'utente",
        "es": "Resaltar o animar los puntos indicadores cuando una aplicación solicita la atención del usuario",
        "fr": "Mettre en évidence ou animer les points indicateurs lorsqu'une application demande l'attention de l'utilisateur",
        "ca": "Ressalta o anima els punts indicadors quan una aplicació sol·licita l'atenció de l'usuari",
        "de": "Indikatorpunkte hervorheben oder animieren, wenn eine Anwendung die Aufmerksamkeit des Benutzers anfordert",
        "uk": "Підсвічувати або анімувати точки-індикатори, коли програма потребує уваги користувача",
        "ru": "Выделять или анимировать индикаторы, когда приложение требует внимания"
    },
    "Applications": {
        "zh_CN": "应用程序",
        "it": "Applicazioni",
        "es": "Aplicaciones",
        "fr": "Applications",
        "ca": "Aplicacions",
        "de": "Anwendungen",
        "uk": "Програми",
        "ru": "Приложения"
    },
    "Built-in Docklets": {
        "zh_CN": "内置微件 (Docklets)",
        "it": "Docklet integrati",
        "es": "Docklets integrados",
        "fr": "Docklets intégrés",
        "ca": "Docklets integrats",
        "de": "Integrierte Docklets",
        "uk": "Вбудовані докліти",
        "ru": "Встроенные доклеты"
    },
    "CPU & RAM Monitor": {
        "zh_CN": "CPU 与内存监控",
        "it": "Monitor CPU e RAM",
        "es": "Monitor de CPU y RAM",
        "fr": "Moniteur CPU et RAM",
        "ca": "Monitor de CPU i RAM",
        "de": "CPU- & RAM-Monitor",
        "uk": "Монітор ЦП та ОЗП",
        "ru": "Монитор ЦП и ОЗУ"
    },
    "Analog Clock": {
        "zh_CN": "模拟时钟",
        "it": "Orologio analogico",
        "es": "Reloj analógico",
        "fr": "Horloge analogique",
        "ca": "Rellotge analògic",
        "de": "Analoge Uhr",
        "uk": "Аналоговий годинник",
        "ru": "Аналоговые часы"
    },
    "Battery Monitor": {
        "zh_CN": "电池监控",
        "it": "Monitor batteria",
        "es": "Monitor de batería",
        "fr": "Moniteur de batterie",
        "ca": "Monitor de bateria",
        "de": "Batteriemonitor",
        "uk": "Монітор батареї",
        "ru": "Монитор батареи"
    },
    "Volume Control": {
        "zh_CN": "音量控制",
        "it": "Controllo volume",
        "es": "Control de volumen",
        "fr": "Contrôle du volume",
        "ca": "Control de volum",
        "de": "Lautstärkeregelung",
        "uk": "Керування гучністю",
        "ru": "Регулятор громкости"
    },
    "Network / Wi-Fi": {
        "zh_CN": "网络 / Wi-Fi",
        "it": "Rete / Wi-Fi",
        "es": "Red / Wi-Fi",
        "fr": "Réseau / Wi-Fi",
        "ca": "Xarxa / Wi-Fi",
        "de": "Netzwerk / WLAN",
        "uk": "Мережа / Wi-Fi",
        "ru": "Сеть / Wi-Fi"
    },
    "Apps & Layout": {
        "zh_CN": "应用与布局",
        "it": "App e Layout",
        "es": "Apps y Diseño",
        "fr": "Apps et Disposition",
        "ca": "Apps i Disposició",
        "de": "Apps & Layout",
        "uk": "Програми та макет",
        "ru": "Приложения и раскладка"
    },
    "Categories & Layout": {
        "zh_CN": "分类与布局",
        "it": "Categorie e Layout",
        "es": "Categorías y Diseño",
        "fr": "Catégories et Disposition",
        "ca": "Categories i Disposició",
        "de": "Kategorien & Layout",
        "uk": "Категорії та макет",
        "ru": "Категории и раскладка"
    },
    "Docklets on Right:": {
        "zh_CN": "插件置于右侧:",
        "it": "Docklet a destra:",
        "es": "Docklets a la derecha:",
        "fr": "Docklets à droite :",
        "ca": "Docklets a la dreta:",
        "de": "Docklets rechts:",
        "uk": "Докліти праворуч:",
        "ru": "Доклеты справа:"
    },
    "Place the Docklets group on the right near the Trash (System Tray style) instead of on the left before applications": {
        "zh_CN": "将插件组放置在右侧回收站旁（系统托盘风格），而不是置于左侧应用程序之前",
        "it": "Posiziona il gruppo dei Docklet a destra vicino al Cestino (stile Vassoio di sistema) invece che a sinistra prima delle applicazioni",
        "es": "Colocar el grupo de Docklets a la derecha junto a la Papelera (estilo bandeja del sistema) en lugar de a la izquierda antes de las aplicaciones",
        "fr": "Placer le groupe de Docklets à droite près de la Corbeille (style barre d'état système) au lieu de la gauche avant les applications",
        "ca": "Col·loca el grup de Docklets a la dreta prop de la Paperera (estil safata del sistema) en lloc de a l'esquerra abans de les aplicacions",
        "de": "Platzieren Sie die Docklet-Gruppe rechts neben dem Papierkorb (System-Tray-Stil) anstatt links vor den Anwendungen",
        "uk": "Розмістити групу доклітів праворуч біля Смітника (у стилі системного лотка) замість ліворуч перед програмами",
        "ru": "Размещать группу доклетов справа возле корзины (как системный лоток), а не слева перед приложениями"
    },
    "WayPlank Always Left:": {
        "zh_CN": "WayPlank 始终居左:",
        "it": "WayPlank sempre a sinistra:",
        "es": "WayPlank siempre a la izquierda:",
        "fr": "WayPlank toujours à gauche :",
        "ca": "WayPlank sempre a l'esquerra:",
        "de": "WayPlank immer links:",
        "uk": "WayPlank завжди ліворуч:",
        "ru": "WayPlank всегда слева:"
    },
    "Always anchor the WayPlank icon at the far left of the dock with its own vertical separator": {
        "zh_CN": "始终将 WayPlank 图标固定在停靠栏最左侧，并带有独立的垂直分隔线",
        "it": "Ancora sempre l'icona di WayPlank all'estrema sinistra del dock con il proprio separatore verticale",
        "es": "Anclar siempre el icono de WayPlank en el extremo izquierdo del dock con su propio separador vertical",
        "fr": "Toujours ancrer l'icône de WayPlank à l'extrême gauche du dock avec son propre séparateur vertical",
        "ca": "Ancora sempre la icona de WayPlank a l'extrem esquerre del dock amb el seu propi separador vertical",
        "de": "Das WayPlank-Symbol immer ganz links im Dock mit einer eigenen vertikalen Trennlinie verankern",
        "uk": "Завжди закріплювати піктограму WayPlank крайньою ліворуч на доці з власним вертикальним розділювачем",
        "ru": "Всегда закреплять значок WayPlank с левого края дока с отдельным вертикальным разделителем"
    },
    "_Hibernate": {
        "zh_CN": "休眠(_H)",
        "it": "_Iberna",
        "es": "_Hibernar",
        "fr": "_Hiberner",
        "ca": "_Hiberna",
        "de": "_Ruhezustand",
        "uk": "_Гібернація",
        "ru": "_Гибернация"
    },
    "H_ybrid Sleep": {
        "zh_CN": "混合睡眠(_Y)",
        "it": "Sospensione i_brida",
        "es": "Suspensión hí_brida",
        "fr": "Veille h_ybride",
        "ca": "Suspensió hí_brida",
        "de": "H_ybrider Energiesparmodus",
        "uk": "Г_ібридний сон",
        "ru": "_Гибридный сон"
    },
    "_UEFI / BIOS...": {
        "zh_CN": "UEFI / BIOS(_U)...",
        "it": "_UEFI / BIOS...",
        "es": "_UEFI / BIOS...",
        "fr": "_UEFI / BIOS...",
        "ca": "_UEFI / BIOS...",
        "de": "_UEFI / BIOS...",
        "uk": "_UEFI / BIOS...",
        "ru": "_UEFI / BIOS..."
    },
    "Reboot to UEFI / BIOS": {
        "zh_CN": "重启进入 UEFI / BIOS",
        "it": "Riavvia in UEFI / BIOS",
        "es": "Reiniciar en UEFI / BIOS",
        "fr": "Redémarrer dans l'UEFI / BIOS",
        "ca": "Reinicia a l'UEFI / BIOS",
        "de": "Neustart ins UEFI / BIOS",
        "uk": "Перезавантажити в UEFI / BIOS",
        "ru": "Перезагрузка в UEFI / BIOS"
    },
    "Are you sure you want to restart your computer and enter the UEFI / BIOS firmware settings?": {
        "zh_CN": "您确定要重启计算机并进入 UEFI / BIOS 固件设置吗？",
        "it": "Sei sicuro di voler riavviare il computer ed entrare nelle impostazioni firmware UEFI / BIOS?",
        "es": "¿Está seguro de que desea reiniciar el equipo y entrar en la configuración de firmware UEFI / BIOS?",
        "fr": "Voulez-vous vraiment redémarrer votre ordinateur et accéder aux paramètres du micrologiciel UEFI / BIOS ?",
        "ca": "Segur que voleu reiniciar l'ordinador i entrar a la configuració del microprogramari UEFI / BIOS?",
        "de": "Möchten Sie den Computer wirklich neu starten und die UEFI-/BIOS-Firmware-Einstellungen öffnen?",
        "uk": "Ви впевнені, що хочете перезавантажити комп'ютер і увійти до налаштувань прошивки UEFI / BIOS?",
        "ru": "Перезагрузить компьютер и войти в настройки прошивки UEFI / BIOS?"
    },
    "UEFI / BIOS": {
        "zh_CN": "UEFI / BIOS",
        "it": "UEFI / BIOS",
        "es": "UEFI / BIOS",
        "fr": "UEFI / BIOS",
        "ca": "UEFI / BIOS",
        "de": "UEFI / BIOS",
        "uk": "UEFI / BIOS",
        "ru": "UEFI / BIOS"
    },
    "Hibernate": {
        "zh_CN": "休眠",
        "it": "Iberna",
        "es": "Hibernar",
        "fr": "Hiberner",
        "ca": "Hiberna",
        "de": "Ruhezustand",
        "uk": "Гібернація",
        "ru": "Гибернация"
    },
    "Save session to disk and power off": {
        "zh_CN": "将当前会话保存到磁盘并关闭电源",
        "it": "Salva la sessione su disco e spegni il computer",
        "es": "Guardar la sesión en el disco y apagar el equipo",
        "fr": "Enregistrer la session sur le disque et éteindre l'ordinateur",
        "ca": "Desa la sessió al disc i apaga l'ordinador",
        "de": "Sitzung auf der Festplatte speichern und ausschalten",
        "uk": "Зберегти сеанс на диск і вимкнути живлення",
        "ru": "Сохранить сеанс на диск и выключить питание"
    },
    "Hibernation is not available on this system (swap or kernel support missing)": {
        "zh_CN": "此系统不支持休眠（缺少交换分区或内核支持）",
        "it": "L'ibernazione non è disponibile su questo sistema (manca il supporto swap o del kernel)",
        "es": "La hibernación no está disponible en este sistema (falta soporte de swap o del kernel)",
        "fr": "L'hibernation n'est pas disponible sur ce système (prise en charge swap ou noyau manquante)",
        "ca": "La hibernació no està disponible en aquest sistema (manca compatibilitat d'intercanvi o del nucli)",
        "de": "Der Ruhezustand ist auf diesem System nicht verfügbar (Swap- oder Kernel-Unterstützung fehlt)",
        "uk": "Гібернація недоступна в цій системі (відсутня підтримка swap або ядра)",
        "ru": "Гибернация недоступна в этой системе (нет подкачки или поддержки ядра)"
    },
    "Hybrid Sleep": {
        "zh_CN": "混合睡眠",
        "it": "Sospensione ibrida",
        "es": "Suspensión híbrida",
        "fr": "Veille hybride",
        "ca": "Suspensió híbrida",
        "de": "Hybrider Energiesparmodus",
        "uk": "Гібридний сон",
        "ru": "Гибридный сон"
    },
    "Save session to disk and put computer into low-power sleep mode": {
        "zh_CN": "将会话保存到磁盘并将计算机置于低功耗睡眠状态",
        "it": "Salva la sessione su disco e metti il computer in sospensione a basso consumo",
        "es": "Guardar la sesión en el disco y poner el equipo en modo de suspensión de bajo consumo",
        "fr": "Enregistrer la session sur le disque et mettre l'ordinateur en veille basse consommation",
        "ca": "Desa la sessió al disc i posa l'ordinador en mode de suspensió de baix consum",
        "de": "Sitzung auf der Festplatte speichern und Computer in den Energiesparmodus versetzen",
        "uk": "Зберегти сеанс на диск і перевести комп'ютер у режим сну з низьким енергоспоживанням",
        "ru": "Сохранить сеанс на диск и перевести компьютер в энергосберегающий режим сна"
    },
    "Hybrid Sleep is not available on this system (swap or kernel support missing)": {
        "zh_CN": "此系统不支持混合睡眠（缺少交换分区或内核支持）",
        "it": "La sospensione ibrida non è disponibile su questo sistema (manca il supporto swap o del kernel)",
        "es": "La suspensión híbrida no está disponible en este sistema (falta soporte de swap o del kernel)",
        "fr": "La veille hybride n'est pas disponible sur ce système (prise en charge swap ou noyau manquante)",
        "ca": "La suspensió híbrida no està disponible en aquest sistema (manca compatibilitat d'intercanvi o del nucli)",
        "de": "Der hybride Energiesparmodus ist auf diesem System nicht verfügbar (Swap- oder Kernel-Unterstützung fehlt)",
        "uk": "Гібридний сон недоступний у цій системі (відсутня підтримка swap або ядра)",
        "ru": "Гибридный сон недоступен в этой системе (нет подкачки или поддержки ядра)"
    },
    "Restart and enter the motherboard UEFI / BIOS firmware settings": {
        "zh_CN": "重启并进入主板 UEFI / BIOS 固件设置",
        "it": "Riavvia il computer ed entra nelle impostazioni firmware UEFI / BIOS della scheda madre",
        "es": "Reiniciar y entrar en la configuración de firmware UEFI / BIOS de la placa base",
        "fr": "Redémarrer et accéder aux paramètres du micrologiciel UEFI / BIOS de la carte mère",
        "ca": "Reinicia i entra a la configuració del microprogramari UEFI / BIOS de la placa base",
        "de": "Neu starten und die UEFI-/BIOS-Firmware-Einstellungen des Mainboards öffnen",
        "uk": "Перезавантажити та увійти до налаштувань прошивки UEFI / BIOS материнської плати",
        "ru": "Перезагрузить и войти в настройки прошивки UEFI / BIOS материнской платы"
    },
    "UEFI / BIOS firmware setup is not supported on this system": {
        "zh_CN": "此系统不支持直接进入 UEFI / BIOS 固件设置",
        "it": "L'accesso diretto al firmware UEFI / BIOS non è supportato su questo sistema",
        "es": "La configuración de firmware UEFI / BIOS no es compatible con este sistema",
        "fr": "L'accès à la configuration du micrologiciel UEFI / BIOS n'est pas pris en charge sur ce système",
        "ca": "La configuració del microprogramari UEFI / BIOS no és compatible amb aquest sistema",
        "de": "Das Öffnen der UEFI-/BIOS-Firmware-Einstellungen wird auf diesem System nicht unterstützt",
        "uk": "Налаштування прошивки UEFI / BIOS не підтримується в цій системі",
        "ru": "Вход в настройки прошивки UEFI / BIOS не поддерживается в этой системе"
    },
    "Reboot to UEFI / BIOS?": {
        "zh_CN": "重启进入 UEFI / BIOS？",
        "it": "Riavviare in UEFI / BIOS?",
        "es": "¿Reiniciar en UEFI / BIOS?",
        "fr": "Redémarrer dans l'UEFI / BIOS ?",
        "ca": "Vols reiniciar a l'UEFI / BIOS?",
        "de": "Ins UEFI / BIOS neu starten?",
        "uk": "Перезавантажити в UEFI / BIOS?",
        "ru": "Перезагрузить в UEFI / BIOS?"
    },
    "Are you sure you want to restart your computer and enter the UEFI / BIOS firmware settings? Unsaved changes will be lost.": {
        "zh_CN": "您确定要重启计算机并进入 UEFI / BIOS 固件设置吗？未保存的更改将会丢失。",
        "it": "Sei sicuro di voler riavviare il computer ed entrare nelle impostazioni firmware UEFI / BIOS? Le modifiche non salvate andranno perse.",
        "es": "¿Está seguro de que desea reiniciar el equipo y entrar en la configuración de firmware UEFI / BIOS? Se perderán los cambios no guardados.",
        "fr": "Voulez-vous vraiment redémarrer votre ordinateur et accéder aux paramètres du micrologiciel UEFI / BIOS ? Les modifications non enregistrées seront perdues.",
        "ca": "Segur que voleu reiniciar l'ordinador i entrar a la configuració del microprogramari UEFI / BIOS? Els canvis no desats es perdran.",
        "de": "Möchten Sie den Computer wirklich neu starten und die UEFI-/BIOS-Firmware-Einstellungen öffnen? Nicht gespeicherte Änderungen gehen verloren.",
        "uk": "Ви впевнені, що хочете перезавантажити комп'ютер і увійти до налаштувань прошивки UEFI / BIOS? Незбережені зміни буде втрачено.",
        "ru": "Перезагрузить компьютер и войти в настройки прошивки UEFI / BIOS? Несохранённые изменения будут потеряны."
    },
    "Not supported by this compositor": {
        "zh_CN": "当前合成器不支持",
        "it": "Non supportato da questo compositor",
        "es": "No compatible con este compositor",
        "fr": "Non pris en charge par ce compositeur",
        "ca": "No compatible amb aquest compositor",
        "de": "Von diesem Compositor nicht unterstützt",
        "uk": "Не підтримується цим композитором",
        "ru": "Не поддерживается этим композитором"
    },
    "Visual Effects": {
        "zh_CN": "视觉效果",
        "it": "Effetti visivi",
        "es": "Efectos visuales",
        "fr": "Effets visuels",
        "ca": "Efectes visuals",
        "de": "Visuelle Effekte",
        "uk": "Візуальні ефекти"
    },
    "Icons Visual Effects": {
        "zh_CN": "图标视觉效果",
        "it": "Effetti visivi icone",
        "es": "Efectos visuales de iconos",
        "fr": "Effets visuels des icônes",
        "ca": "Efectes visuals de les icones",
        "de": "Visuelle Symboleffekte",
        "uk": "Візуальні ефекти піктограм",
        "ru": "Визуальные эффекты значков"
    },
    "Focused App:": {
        "zh_CN": "焦点应用:",
        "it": "App attiva:",
        "es": "App activa:",
        "fr": "App active :",
        "ca": "App activa:",
        "de": "Aktive App:",
        "uk": "Активна програма:",
        "ru": "Активное приложение:"
    },
    "Highlight style for the currently focused application on the dock": {
        "zh_CN": "停靠栏上当前焦点应用程序的高亮样式",
        "it": "Stile di evidenziazione per l'applicazione attualmente attiva sul dock",
        "es": "Estilo de resaltado para la aplicación enfocada actualmente en el dock",
        "fr": "Style de mise en valeur de l'application actuellement active sur le dock",
        "ca": "Estil de ressaltat per a l'aplicació enfocada actualment al dock",
        "de": "Hervorhebungsstil für die aktuell fokussierte Anwendung im Dock",
        "uk": "Стиль підсвічування для поточної активної програми на доці",
        "ru": "Стиль выделения приложения, находящегося в фокусе"
    },
    "Icon Glow": {
        "zh_CN": "图标光晕",
        "it": "Alone icona",
        "es": "Resplandor",
        "fr": "Halo d'icône",
        "ca": "Halo d'icona",
        "de": "Symbolleuchten",
        "uk": "Сяйво піктограми",
        "ru": "Свечение значка"
    },
    "Classic Box": {
        "zh_CN": "经典方框",
        "it": "Riquadro classico",
        "es": "Cuadro clásico",
        "fr": "Cadre classique",
        "ca": "Marc clàssic",
        "de": "Klassischer Rahmen",
        "uk": "Класична рамка",
        "ru": "Классическая рамка"
    },
    "None": {
        "zh_CN": "无",
        "it": "Nessuno",
        "es": "Ninguno",
        "fr": "Aucun",
        "ca": "Cap",
        "de": "Keine",
        "uk": "Немає",
        "ru": "Нет"
    },
    "Launch Effect:": {
        "zh_CN": "启动效果:",
        "it": "Effetto avvio:",
        "es": "Efecto inicio:",
        "fr": "Effet lancement :",
        "ca": "Efecte d'inici:",
        "de": "Starteffekt:",
        "uk": "Ефект запуску:",
        "ru": "Эффект запуска:"
    },
    "Animation played when launching or clicking an application icon": {
        "zh_CN": "启动或点击应用程序图标时播放的动画效果",
        "it": "Animazione riprodotta all'avvio o al clic sull'icona di un'applicazione",
        "es": "Animación reproducida al iniciar o hacer clic en el icono de una aplicación",
        "fr": "Animation jouée lors du lancement ou du clic sur l'icône d'une application",
        "ca": "Animació reproduïda en iniciar o fer clic a la icona d'una aplicació",
        "de": "Animation beim Starten oder Anklicken eines Anwendungssymbols",
        "uk": "Анімація під час запуску або клацання на піктограмі програми",
        "ru": "Анимация при запуске приложения или щелчке по его значку"
    },
    "Bounce": {
        "zh_CN": "弹跳",
        "it": "Rimbalzo",
        "es": "Rebote",
        "fr": "Rebond",
        "ca": "Rebot",
        "de": "Hüpfen",
        "uk": "Стрибок",
        "ru": "Подпрыгивание"
    },
    "Pulse": {
        "zh_CN": "脉冲",
        "it": "Impulso",
        "es": "Pulso",
        "fr": "Impulsion",
        "ca": "Pols",
        "de": "Impuls",
        "uk": "Імпульс",
        "ru": "Пульсация"
    },
    "Spotlight": {
        "zh_CN": "聚光灯",
        "it": "Riflettore",
        "es": "Foco",
        "fr": "Projecteur",
        "ca": "Focus",
        "de": "Scheinwerfer",
        "uk": "Прожектор",
        "ru": "Прожектор"
    },
    "Rounded Card": {
        "zh_CN": "圆角卡片",
        "it": "Scheda arrotondata",
        "es": "Tarjeta redondeada",
        "fr": "Carte arrondie",
        "ca": "Targeta arrodonida",
        "de": "Abgerundete Karte",
        "uk": "Округлена картка",
        "ru": "Скруглённая карточка"
    },
    "Accent Bar": {
        "zh_CN": "强调灯条",
        "it": "Barra d'accento",
        "es": "Barra de acento",
        "fr": "Barre d'accentuation",
        "ca": "Barra d'accent",
        "de": "Akzentbalken",
        "uk": "Акцентна смужка",
        "ru": "Акцентная полоса"
    },
    "Rim Halo": {
        "zh_CN": "边缘光环",
        "it": "Alone perimetrale",
        "es": "Halo perimetral",
        "fr": "Halo de contour",
        "ca": "Halo perimetral",
        "de": "Randleuchten",
        "uk": "Контурне сяйво",
        "ru": "Ободок-ореол"
    },
    "Floor Reflection": {
        "zh_CN": "底板倒影",
        "it": "Riflesso sul piano",
        "es": "Reflejo en la base",
        "fr": "Reflet sur le socle",
        "ca": "Reflex a la base",
        "de": "Bodenspiegelung",
        "uk": "Віддзеркалення",
        "ru": "Отражение на полу"
    },
    "Elastic": {
        "zh_CN": "弹性弹跳",
        "it": "Elastico",
        "es": "Elástico",
        "fr": "Élastique",
        "ca": "Elàstic",
        "de": "Elastisch",
        "uk": "Пружний",
        "ru": "Упругость"
    },
    "Spring": {
        "zh_CN": "弹簧按压",
        "it": "Molla",
        "es": "Resorte",
        "fr": "Ressort",
        "ca": "Molla",
        "de": "Federnd",
        "uk": "Пружина",
        "ru": "Пружина"
    },
    "Ripple": {
        "zh_CN": "涟漪波纹",
        "it": "Onda d'urto",
        "es": "Onda expansiva",
        "fr": "Onde",
        "ca": "Ona",
        "de": "Welle",
        "uk": "Хвиля",
        "ru": "Рябь"
    },
    "Flip": {
        "zh_CN": "翻转旋转",
        "it": "Rotazione",
        "es": "Giro",
        "fr": "Rotation",
        "ca": "Gir",
        "de": "Drehung",
        "uk": "Обертання",
        "ru": "Переворот"
    },
    "Swing": {
        "zh_CN": "钟摆摇晃",
        "it": "Oscillazione",
        "es": "Oscilación",
        "fr": "Balancier",
        "ca": "Oscil·lació",
        "de": "Pendel",
        "uk": "Маятник",
        "ru": "Покачивание"
    },
    "Flash": {
        "zh_CN": "闪光高亮",
        "it": "Lampo",
        "es": "Destello",
        "fr": "Éclat",
        "ca": "Flaix",
        "de": "Aufblitzen",
        "uk": "Спалах",
        "ru": "Вспышка"
    },
    "Add Effect:": {
        "zh_CN": "添加动效:",
        "it": "Effetto aggiunta:",
        "es": "Efecto al añadir:",
        "fr": "Effet d'ajout :",
        "ca": "Efecte d'addició:",
        "de": "Hinzufügen-Effekt:",
        "uk": "Ефект додавання:",
        "ru": "Эффект добавления:"
    },
    "Remove Effect:": {
        "zh_CN": "移除动效:",
        "it": "Effetto rimozione:",
        "es": "Efecto al quitar:",
        "fr": "Effet de retrait :",
        "ca": "Efecte de retirada:",
        "de": "Entfernen-Effekt:",
        "uk": "Ефект вилучення:",
        "ru": "Эффект удаления:"
    },
    "Animation played when pinning or dropping an icon onto the dock": {
        "zh_CN": "将图标固定或拖放到停靠栏时播放的动画效果",
        "it": "Animazione riprodotta quando si fissa o si trascina un'icona sul dock",
        "es": "Animación reproducida al anclar o soltar un icono en el dock",
        "fr": "Animation jouée lors de l'épinglage ou du dépôt d'une icône sur le dock",
        "ca": "Animació reproduïda en ancorar o deixar anar una icona al dock",
        "de": "Animation beim Anheften oder Ablegen eines Symbols im Dock",
        "uk": "Анімація під час закріплення або перетягування піктограми на док",
        "ru": "Анимация при закреплении или перетаскивании значка на док"
    },
    "Poof Appear": {
        "zh_CN": "青烟显现",
        "it": "Comparsa fumo",
        "es": "Aparición humo",
        "fr": "Apparition fumée",
        "ca": "Aparició fum",
        "de": "Rauch-Erscheinen",
        "uk": "Поява з диму",
        "ru": "Появление из облачка"
    },
    "Grow & Fade": {
        "zh_CN": "放大淡入",
        "it": "Crescita e dissolvenza",
        "es": "Crecer y aparecer",
        "fr": "Agrandir et fondre",
        "ca": "Créixer i aparèixer",
        "de": "Wachsen & Einblenden",
        "uk": "Збільшення і поява",
        "ru": "Рост и появление"
    },
    "Unwind Spin": {
        "zh_CN": "旋涡展开",
        "it": "Spirale inversa",
        "es": "Giro desplegable",
        "fr": "Spirale inversée",
        "ca": "Espiral inversa",
        "de": "Aufdreh-Wirbel",
        "uk": "Зворотне обертання",
        "ru": "Раскручивание"
    },
    "Shard Assemble": {
        "zh_CN": "碎片重组",
        "it": "Ricomposizione",
        "es": "Ensamblar fragmentos",
        "fr": "Assemblage d'éclats",
        "ca": "Recomposició",
        "de": "Splitter-Aufbau",
        "uk": "Збирання осколків",
        "ru": "Сборка осколков"
    },
    "Materialize": {
        "zh_CN": "凝聚成型",
        "it": "Materializzazione",
        "es": "Materializar",
        "fr": "Matérialiser",
        "ca": "Materialitzar",
        "de": "Materialisieren",
        "uk": "Матеріалізація",
        "ru": "Материализация"
    },
    "3D Flip In": {
        "zh_CN": "3D翻入",
        "it": "Capovolta 3D",
        "es": "Giro 3D entrada",
        "fr": "Retournement 3D",
        "ca": "Gir 3D entrada",
        "de": "3D-Eindrehen",
        "uk": "3D-поворот",
        "ru": "3D-переворот"
    },
    "Pulse Converge": {
        "zh_CN": "冲击波汇聚",
        "it": "Convergenza onda",
        "es": "Onda convergente",
        "fr": "Onde convergente",
        "ca": "Ona convergent",
        "de": "Wellen-Konvergenz",
        "uk": "Збіжна хвиля",
        "ru": "Сходящаяся волна"
    },
    "Pixel Assemble": {
        "zh_CN": "像素聚合",
        "it": "Assemblaggio pixel",
        "es": "Ensamblaje píxeles",
        "fr": "Assemblage pixels",
        "ca": "Assemblatge píxels",
        "de": "Pixel-Aufbau",
        "uk": "Збирання пікселів",
        "ru": "Сборка пикселей"
    },
    "World Clock": {
        "zh_CN": "世界时钟",
        "it": "Orologio mondiale",
        "es": "Reloj mundial",
        "fr": "Horloge mondiale",
        "ca": "Rellotge mundial",
        "de": "Weltuhr",
        "uk": "Світовий годинник",
        "ru": "Мировые часы"
    },
    "_World Clock": {
        "zh_CN": "世界时钟(_W)",
        "it": "Orologio _mondiale",
        "es": "Reloj _mundial",
        "fr": "Horloge _mondiale",
        "ca": "Rellotge _mundial",
        "de": "_Weltuhr",
        "uk": "Світовий _годинник",
        "ru": "_Мировые часы"
    },
    "Click to open world map": {
        "zh_CN": "点击打开世界地图",
        "it": "Clicca per aprire il mappamondo",
        "es": "Haz clic para abrir el mapa mundial",
        "fr": "Cliquez pour ouvrir la carte du monde",
        "ca": "Fes clic per obrir el mapamundi",
        "de": "Klicken, um die Weltkarte zu öffnen",
        "uk": "Натисніть, щоб відкрити карту світу",
        "ru": "Нажмите, чтобы открыть карту мира"
    },
    "Open World Clock & Map...": {
        "zh_CN": "打开世界时钟与地图...",
        "it": "Apri orologio mondiale e mappa...",
        "es": "Abrir reloj mundial y mapa...",
        "fr": "Ouvrir l'horloge mondiale et la carte...",
        "ca": "Obre el rellotge mundial i el mapa...",
        "de": "Weltuhr & Karte öffnen...",
        "uk": "Відкрити світовий годинник і карту...",
        "ru": "Открыть мировые часы и карту..."
    },
    "24-Hour Format": {
        "zh_CN": "24 小时制",
        "it": "Formato 24 ore",
        "es": "Formato 24 horas",
        "fr": "Format 24 heures",
        "ca": "Format de 24 hores",
        "de": "24-Stunden-Format",
        "uk": "24-годинний формат",
        "ru": "24-часовой формат"
    },
    "Show Seconds": {
        "zh_CN": "显示秒数",
        "it": "Mostra secondi",
        "es": "Mostrar segundos",
        "fr": "Afficher les secondes",
        "ca": "Mostra els segons",
        "de": "Sekunden anzeigen",
        "uk": "Показувати секунди",
        "ru": "Показывать секунды"
    },
    "24h": {
        "zh_CN": "24小时",
        "it": "24h",
        "es": "24h",
        "fr": "24h",
        "ca": "24h",
        "de": "24h",
        "uk": "24г",
        "ru": "24ч"
    },
    "Sec": {
        "zh_CN": "秒",
        "it": "Sec",
        "es": "Seg",
        "fr": "Sec",
        "ca": "Seg",
        "de": "Sek",
        "uk": "Сек",
        "ru": "Сек"
    },
    "Reset": {
        "zh_CN": "重置",
        "it": "Ripristina",
        "es": "Restablecer",
        "fr": "Réinitialiser",
        "ca": "Restableix",
        "de": "Zurücksetzen",
        "uk": "Скинути",
        "ru": "Сбросить"
    },
    "Reset Defaults": {
        "zh_CN": "恢复默认",
        "it": "Ripristina predefiniti",
        "es": "Restablecer valores predeterminados",
        "fr": "Rétablir les valeurs par défaut",
        "ca": "Restableix els valors predeterminats",
        "de": "Standard wiederherstellen",
        "uk": "Скинути до типових",
        "ru": "Сбросить по умолчанию"
    },
    "Local": {
        "zh_CN": "本地",
        "it": "Locale",
        "es": "Local",
        "fr": "Local",
        "ca": "Local",
        "de": "Lokal",
        "uk": "Місцевий",
        "ru": "Местное"
    },
    "Tomorrow": {
        "zh_CN": "明天",
        "it": "Domani",
        "es": "Mañana",
        "fr": "Demain",
        "ca": "Demà",
        "de": "Morgen",
        "uk": "Завтра",
        "ru": "Завтра"
    },
    "Yesterday": {
        "zh_CN": "昨天",
        "it": "Ieri",
        "es": "Ayer",
        "fr": "Hier",
        "ca": "Ahir",
        "de": "Gestern",
        "uk": "Вчора",
        "ru": "Вчера"
    },
    "Click any city on the map to add or remove it, or search below:": {
        "zh_CN": "点击地图上的任意城市进行添加或移除，或在下方搜索：",
        "it": "Clicca qualsiasi città sulla mappa per aggiungerla o rimuoverla, oppure cerca qui sotto:",
        "es": "Haz clic en cualquier ciudad del mapa para añadirla o quitarla, o busca abajo:",
        "fr": "Cliquez sur une ville de la carte pour l'ajouter ou la retirer, ou recherchez ci-dessous :",
        "ca": "Fes clic a qualsevol ciutat del mapa per afegir-la o treure-la, o cerca a sota:",
        "de": "Klicken Sie auf eine Stadt auf der Karte, um sie hinzuzufügen/zu entfernen, oder suchen Sie unten:",
        "uk": "Натисніть будь-яке місто на карті, щоб додати або вилучити його, або шукайте нижче:",
        "ru": "Нажмите на любой город на карте, чтобы добавить или удалить его, или найдите ниже:"
    },
    "Search city, country, or timezone (e.g. Tokyo, UTC+9, New York)...": {
        "zh_CN": "搜索城市、国家或时区（如 Tokyo、UTC+9、New York）...",
        "it": "Cerca città, paese o fuso orario (es. Tokyo, UTC+9, New York)...",
        "es": "Buscar ciudad, país o zona horaria (ej. Tokyo, UTC+9, New York)...",
        "fr": "Rechercher ville, pays ou fuseau horaire (ex. Tokyo, UTC+9, New York)...",
        "ca": "Cerca ciutat, país o fus horari (p. ex. Tokyo, UTC+9, New York)...",
        "de": "Stadt, Land oder Zeitzone suchen (z. B. Tokyo, UTC+9, New York)...",
        "uk": "Пошук міста, країни або часового поясу (напр. Tokyo, UTC+9, New York)...",
        "ru": "Поиск города, страны или часового пояса (напр. Tokyo, UTC+9, New York)..."
    },
    "No world clocks selected. Click any city on the map above to add one.": {
        "zh_CN": "未选择世界时钟。点击上方地图中的任意城市即可添加。",
        "it": "Nessun orologio mondiale selezionato. Clicca una città sulla mappa sopra per aggiungerne uno.",
        "es": "No hay relojes mundiales seleccionados. Haz clic en cualquier ciudad del mapa superior para añadir uno.",
        "fr": "Aucune horloge mondiale sélectionnée. Cliquez sur une ville sur la carte ci-dessus pour en ajouter une.",
        "ca": "No hi ha cap rellotge mundial seleccionat. Fes clic a qualsevol ciutat del mapa per afegir-ne un.",
        "de": "Keine Weltuhren ausgewählt. Klicken Sie oben auf der Karte auf eine Stadt, um eine hinzuzufügen.",
        "uk": "Світові годинники не вибрано. Натисніть на будь-яке місто на карті вище, щоб додати.",
        "ru": "Мировые часы не выбраны. Нажмите на любой город на карте выше, чтобы добавить."
    },
    "Copy Time": {
        "zh_CN": "复制时间",
        "it": "Copia orario",
        "es": "Copiar hora",
        "fr": "Copier l'heure",
        "ca": "Copia l'hora",
        "de": "Uhrzeit kopieren",
        "uk": "Копіювати час",
        "ru": "Копировать время"
    },
    "Remove": {
        "zh_CN": "移除",
        "it": "Rimuovi",
        "es": "Quitar",
        "fr": "Retirer",
        "ca": "Treu",
        "de": "Entfernen",
        "uk": "Вилучити",
        "ru": "Удалить"
    },
    "Add": {
        "zh_CN": "添加",
        "it": "Aggiungi",
        "es": "Añadir",
        "fr": "Ajouter",
        "ca": "Afegeix",
        "de": "Hinzufügen",
        "uk": "Додати",
        "ru": "Добавить"
    },
    "No matching city found.": {
        "zh_CN": "未找到匹配的城市。",
        "it": "Nessuna città corrispondente trovata.",
        "es": "No se encontró ninguna ciudad coincidente.",
        "fr": "Aucune ville correspondante trouvée.",
        "ca": "No s'ha trobat cap ciutat coincident.",
        "de": "Keine passende Stadt gefunden.",
        "uk": "Відповідних міст не знайдено.",
        "ru": "Подходящих городов не найдено."
    },
    "Search Online": {
        "zh_CN": "在线搜索",
        "it": "Cerca online",
        "es": "Buscar en línea",
        "fr": "Rechercher en ligne",
        "ca": "Cerca en línia",
        "de": "Online suchen",
        "uk": "Шукати онлайн",
        "ru": "Искать онлайн"
    },
    "Search any city or town worldwide online": {
        "zh_CN": "在线搜索全球任意城市或城镇",
        "it": "Cerca online qualsiasi città o comune nel mondo",
        "es": "Buscar en línea cualquier ciudad o localidad del mundo",
        "fr": "Rechercher en ligne n'importe quelle ville dans le monde",
        "ca": "Cerca en línia qualsevol ciutat o municipi del món",
        "de": "Beliebige Stadt weltweit online suchen",
        "uk": "Шукати онлайн будь-яке місто світу",
        "ru": "Найти онлайн любой город мира"
    },
    "Searching online...": {
        "zh_CN": "正在在线搜索...",
        "it": "Ricerca online in corso...",
        "es": "Buscando en línea...",
        "fr": "Recherche en ligne...",
        "ca": "Cercant en línia...",
        "de": "Online-Suche läuft...",
        "uk": "Пошук онлайн...",
        "ru": "Поиск онлайн..."
    },
    "Unpin Effect:": {
        "zh_CN": "移除动效:",
        "it": "Effetto rimozione:",
        "es": "Efecto al quitar:",
        "fr": "Effet de retrait :",
        "ca": "Efecte de retirada:",
        "de": "Entfernen-Effekt:",
        "uk": "Ефект вилучення:",
        "ru": "Эффект открепления:"
    },
    "Animation played when removing or unpinning an icon from the dock": {
        "zh_CN": "从停靠栏移除或取消固定图标时播放的动画效果",
        "it": "Animazione riprodotta quando si rimuove o si sblocca un'icona dal dock",
        "es": "Animación reproducida al quitar o desanclar un icono del dock",
        "fr": "Animation jouée lors du retrait ou du détachement d'une icône du dock",
        "ca": "Animació reproduïda en retirar o desancorar una icona del dock",
        "de": "Animation beim Entfernen oder Lösen eines Symbols aus dem Dock",
        "uk": "Анімація під час вилучення або відкріплення піктограми з дока",
        "ru": "Анимация при удалении или откреплении значка из дока"
    },
    "Poof Cloud": {
        "zh_CN": "经典青烟",
        "it": "Nuvola di fumo",
        "es": "Nube de humo",
        "fr": "Nuage de fumée",
        "ca": "Núvol de fum",
        "de": "Rauchwolke",
        "uk": "Хмарка диму",
        "ru": "Облачко"
    },
    "Shrink & Fade": {
        "zh_CN": "缩小淡出",
        "it": "Riduci e dissolvi",
        "es": "Encoger y desvanecer",
        "fr": "Réduire et fondre",
        "ca": "Encongir i esvair",
        "de": "Schrumpfen & Ausblenden",
        "uk": "Зменшення і згасання",
        "ru": "Сжатие и исчезновение"
    },
    "Implode Spin": {
        "zh_CN": "漩涡坍缩",
        "it": "Vortice implosivo",
        "es": "Vórtice implosivo",
        "fr": "Vortex implosif",
        "ca": "Vòrtex implosiu",
        "de": "Wirbel-Implosion",
        "uk": "Вихровий колапс",
        "ru": "Схлопывание с вращением"
    },
    "Shatter Burst": {
        "zh_CN": "碎裂迸射",
        "it": "Frammenti esplosivi",
        "es": "Fragmentos explosivos",
        "fr": "Éclats dispersés",
        "ca": "Fragments explosius",
        "de": "Splitterexplosion",
        "uk": "Розліт уламків",
        "ru": "Разлёт осколков"
    },
    "Vaporize": {
        "zh_CN": "星火升腾",
        "it": "Vaporizzazione",
        "es": "Vaporización",
        "fr": "Vaporisation",
        "ca": "Vaporització",
        "de": "Verdampfen",
        "uk": "Випаровування",
        "ru": "Испарение"
    },
    "3D Tumble": {
        "zh_CN": "3D 翻滚远去",
        "it": "Capriola 3D",
        "es": "Giro 3D",
        "fr": "Bascule 3D",
        "ca": "Tombarella 3D",
        "de": "3D-Taumeln",
        "uk": "3D-переворот",
        "ru": "3D-кувырок"
    },
    "Shockwave": {
        "zh_CN": "冲击光环",
        "it": "Onda d'urto concentrica",
        "es": "Onda de choque",
        "fr": "Onde de choc",
        "ca": "Ona de xoc",
        "de": "Druckwelle",
        "uk": "Ударна хвиля",
        "ru": "Ударная волна"
    },
    "Pixel Dissolve": {
        "zh_CN": "像素消融",
        "it": "Dissolvenza pixel",
        "es": "Disolución de píxeles",
        "fr": "Dissolution en pixels",
        "ca": "Dissolució de píxels",
        "de": "Pixel-Auflösung",
        "uk": "Піксельне розчинення",
        "ru": "Растворение пикселей"
    },
    "Reserve screen space matching the dock thickness (Panel Mode) so maximized windows tile without overlapping the dock; enabling this automatically turns off Hide Dock and Icon Zoom, and enabling either automatically turns off Reserve Screen Space": {
        "zh_CN": "按停靠栏厚度预留屏幕边缘空间（面板模式），使最大化窗口自动平铺而不重叠；开启此项将自动关闭“隐藏停靠栏”与“图标缩放”，而开启这两项中的任意一项将自动关闭“预留屏幕空间”",
        "it": "Riserva spazio sullo schermo pari allo spessore del dock (Modalità Pannello) affinché le finestre massimizzate non si sovrappongano; attivandolo si disattivano automaticamente Nascondi dock e Ingrandimento icone, mentre attivando uno dei due si disattiva automaticamente Riserva spazio schermo",
        "es": "Reserva espacio en pantalla igual al grosor del dock (Modo Panel) para que las ventanas maximizadas no se superpongan; al activarlo se desactivan automáticamente Ocultar dock y Zoom de iconos, y al activar cualquiera de ambos se desactiva automáticamente Reservar espacio en pantalla",
        "fr": "Réserve un espace d'écran égal à l'épaisseur du dock (Mode Panneau) afin que les fenêtres maximisées ne le chevauchent pas ; l'activer désactive automatiquement Masquer le dock et Zoom des icônes, et activer l'un des deux désactive automatiquement Réserver l'espace d'écran",
        "ca": "Reserva espai de pantalla igual al gruix del dock (Mode Plafó) perquè les finestres maximitzades no s'hi superposin; en activar-ho es desactiven automàticament Amaga el dock i Zoom de les icones, i en activar qualsevol dels dos es desactiva automàticament Reserva espai de pantalla",
        "de": "Reserviert Bildschirmplatz entsprechend der Dock-Dicke (Leistenmodus), sodass maximierte Fenster das Dock nicht überlappen; beim Aktivieren werden Dock ausblenden und Symbol-Vergrößerung automatisch deaktiviert, und beim Aktivieren einer dieser Optionen wird Bildschirmplatz reservieren automatisch deaktiviert",
        "uk": "Резервує простір екрана відповідно до товщини дока (режим панелі), щоб максимізовані вікна не перекривали док; увімкнення автоматично вимикає «Приховувати док» і «Збільшення піктограм», а увімкнення будь-якої з них автоматично вимикає «Резервувати простір екрана»",
        "ru": "Резервировать место на экране по толщине дока (режим панели), чтобы развёрнутые окна не перекрывали док; включение автоматически отключает «Скрывать док» и «Увеличение значков», а включение любого из них автоматически отключает «Резервировать место на экране»"
    },
    "Effect Duration:": {
        "zh_CN": "动画时长:",
        "it": "Durata effetti:",
        "es": "Duración de efectos:",
        "fr": "Durée des effets :",
        "ca": "Durada dels efectes:",
        "de": "Effektdauer:",
        "uk": "Тривалість ефектів:",
        "ru": "Длительность эффекта:"
    },
    "Duration in milliseconds (300 ms to 1500 ms) for icon visual animations": {
        "zh_CN": "图标视觉动画持续时间（300 毫秒至 1500 毫秒）",
        "it": "Durata in millisecondi (da 300 ms a 1500 ms) delle animazioni visive delle icone",
        "es": "Duración en milisegundos (de 300 ms a 1500 ms) de las animaciones visuales de los iconos",
        "fr": "Durée en millisecondes (de 300 ms à 1500 ms) des animations visuelles des icônes",
        "ca": "Durada en mil·lisegons (de 300 ms a 1500 ms) de les animacions visuals de les icones",
        "de": "Dauer der visuellen Symbolanimationen in Millisekunden (300 ms bis 1500 ms)",
        "uk": "Тривалість візуальних анімацій піктограм у мілісекундах (від 300 мс до 1500 мс)",
        "ru": "Длительность анимаций значков в миллисекундах (от 300 до 1500 мс)"
    },
    "Welcome to WayPlank": {
        "zh_CN": "欢迎使用 WayPlank",
        "it": "Benvenuto in WayPlank",
        "es": "Bienvenido a WayPlank",
        "fr": "Bienvenue dans WayPlank",
        "ca": "Us donem la benvinguda a WayPlank",
        "de": "Willkommen bei WayPlank",
        "uk": "Ласкаво просимо до WayPlank",
        "ru": "Добро пожаловать в WayPlank"
    },
    "Your existing Plank launchers, folders and compatible settings have been imported safely without modifying ~/.config/plank. Choose how you want WayPlank to start:": {
        "zh_CN": "您现有的 Plank 启动器、文件夹和兼容设置已安全导入，且未修改 ~/.config/plank。请选择 WayPlank 的启动方式：",
        "it": "I tuoi launcher, le cartelle e le impostazioni compatibili di Plank sono stati importati in sicurezza senza modificare ~/.config/plank. Scegli come avviare WayPlank:",
        "es": "Sus lanzadores, carpetas y ajustes compatibles de Plank se han importado de forma segura sin modificar ~/.config/plank. Elija cómo desea iniciar WayPlank:",
        "fr": "Vos lanceurs, dossiers et paramètres compatibles de Plank ont été importés en toute sécurité sans modifier ~/.config/plank. Choisissez comment démarrer WayPlank :",
        "ca": "Els vostres llançadors, carpetes i paràmetres compatibles de Plank s'han importat de manera segura sense modificar ~/.config/plank. Trieu com voleu iniciar WayPlank:",
        "de": "Ihre vorhandenen Plank-Starter, Ordner und kompatiblen Einstellungen wurden sicher importiert, ohne ~/.config/plank zu verändern. Wählen Sie, wie WayPlank starten soll:",
        "uk": "Ваші наявні пускачі, теки та сумісні параметри Plank безпечно імпортовано без зміни ~/.config/plank. Оберіть спосіб запуску WayPlank:",
        "ru": "Существующие значки запуска, папки и совместимые параметры Plank безопасно импортированы без изменения ~/.config/plank. Выберите, как запустить WayPlank:"
    },
    "Choose how you want to initialize your dock:": {
        "zh_CN": "请选择您的程序坞初始化方式：",
        "it": "Scegli come inizializzare il tuo dock:",
        "es": "Elija cómo desea inicializar su dock:",
        "fr": "Choisissez comment initialiser votre dock :",
        "ca": "Trieu com voleu inicialitzar el vostre dock:",
        "de": "Wählen Sie, wie Ihr Dock initialisiert werden soll:",
        "uk": "Оберіть спосіб ініціалізації вашого дока:",
        "ru": "Выберите способ начальной настройки дока:"
    },
    "WayPlank Classic": {
        "zh_CN": "WayPlank 经典模式",
        "it": "WayPlank Classic",
        "es": "WayPlank Clásico",
        "fr": "WayPlank Classique",
        "ca": "WayPlank Clàssic",
        "de": "WayPlank Klassisch",
        "uk": "WayPlank Класичний",
        "ru": "WayPlank Классический"
    },
    "Start classical near old Plank and discover at your pace": {
        "zh_CN": "以贴近传统 Plank 的经典方式启动，按您的节奏逐步探索",
        "it": "Inizia vicino al classico Plank e scopri le novità al tuo ritmo",
        "es": "Inicie cerca del Plank clásico y descubra las novedades a su propio ritmo",
        "fr": "Démarrez proche du Plank classique et découvrez les nouveautés à votre rythme",
        "ca": "Inicieu a prop del Plank clàssic i descobriu les novetats al vostre ritme",
        "de": "Starten Sie klassisch wie beim alten Plank und entdecken Sie Neues in Ihrem Tempo",
        "uk": "Почніть у класичному стилі старого Plank і відкривайте нове у власному темпі",
        "ru": "Классический старт в духе старого Plank: новые возможности осваиваются постепенно"
    },
    "Keeps your dock minimal in Free Mode with your existing items, core pinned applications and Trash, without auto-adding category folders or accordion drawers.": {
        "zh_CN": "在自由模式下保持极简程序坞，仅保留您现有的项目、核心固定应用和回收站，不自动添加分类文件夹或折叠抽屉。",
        "it": "Mantiene il dock minimale in Modalità Libera con i tuoi elementi esistenti, le applicazioni fissate essenziali e il Cestino, senza aggiungere automaticamente cartelle di categoria o cassetti a fisarmonica.",
        "es": "Mantiene su dock minimalista en Modo Libre con sus elementos existentes, aplicaciones ancladas esenciales y la Papelera, sin añadir automáticamente carpetas de categorías ni cajones en acordeón.",
        "fr": "Garde votre dock minimaliste en Mode Libre avec vos éléments existants, les applications épinglées essentielles et la Corbeille, sans ajouter automatiquement des dossiers de catégories ou des tiroirs accordéon.",
        "ca": "Manté el dock minimalista en Mode Lliure amb els vostres elements existents, les aplicacions fixades essencials i la Paperera, sense afegir automàticament carpetes de categories ni calaixos en acordió.",
        "de": "Hält Ihr Dock im freien Modus minimalistisch mit Ihren vorhandenen Elementen, angehefteten Kernanwendungen und dem Papierkorb, ohne automatisch Kategorieordner oder Akkordeon-Schubladen hinzuzufügen.",
        "uk": "Зберігає док мінімалістичним у вільному режимі з наявними елементами, основними закріпленими програмами та Смітником, без автоматичного додавання тек категорій чи шухляд-акордеонів.",
        "ru": "Сохраняет минималистичный док в свободном режиме с существующими элементами, основными закреплёнными приложениями и корзиной, без автоматического добавления папок категорий и выдвижных панелей."
    },
    "Start Classic": {
        "zh_CN": "启用经典模式",
        "it": "Avvia Classic",
        "es": "Iniciar Clásico",
        "fr": "Démarrer en Classique",
        "ca": "Inicia en Clàssic",
        "de": "Klassisch starten",
        "uk": "Запустити класичний",
        "ru": "Начать: Классический"
    },
    "WayPlank Explorer": {
        "zh_CN": "WayPlank 探索模式",
        "it": "WayPlank Explorer",
        "es": "WayPlank Explorer",
        "fr": "WayPlank Explorer",
        "ca": "WayPlank Explorer",
        "de": "WayPlank Explorer",
        "uk": "WayPlank Експлорер",
        "ru": "WayPlank Исследователь"
    },
    "Start modern with all new features in the best experience spot": {
        "zh_CN": "以最佳体验配置启用全部现代新功能",
        "it": "Inizia in modalità moderna con tutte le nuove funzioni nella configurazione ottimale",
        "es": "Inicie en modo moderno con todas las nuevas funciones en el punto óptimo de experiencia",
        "fr": "Démarrez en mode moderne avec toutes les nouvelles fonctionnalités dans la configuration optimale",
        "ca": "Inicieu en mode modern amb totes les noves funcions en la configuració òptima",
        "de": "Starten Sie modern mit allen neuen Funktionen in der optimalen Einstellung",
        "uk": "Почніть у сучасному режимі з усіма новими функціями в оптимальній конфігурації",
        "ru": "Современный старт со всеми новыми возможностями в оптимальной конфигурации"
    },
    "Enables Smart Categorized Layout, 4 Application Folder Drawers, System Tray Docklets with Accordion, Smart Pinned Apps Accordion, and Window Preview Cards.": {
        "zh_CN": "启用智能分类布局、4 个应用分类文件夹抽屉、带折叠功能的系统托盘插件、智能固定应用折叠以及多窗口预览卡片。",
        "it": "Attiva il Layout Categorizzato Intelligente, 4 Cartelle Applicazioni, i Docklet di sistema con Fisarmonica, la Fisarmonica Intelligente per le App Fissate e le Schede di Anteprima Finestre.",
        "es": "Activa el Diseño Categorizado Inteligente, 4 Carpetas de Aplicaciones, Docklets de bandeja con Acordeón, Acordeón Inteligente de Apps Ancladas y Tarjetas de Vista Previa.",
        "fr": "Active la disposition catégorisée intelligente, 4 tiroirs de dossiers d'applications, les docklets système en accordéon, l'accordéon intelligent des apps épinglées et les cartes d'aperçu des fenêtres.",
        "ca": "Activa la disposició categoritzada intel·ligent, 4 carpetes d'aplicacions, els docklets de safata amb acordió, l'acordió intel·ligent d'apps fixades i les targetes de previsualització.",
        "de": "Aktiviert intelligentes kategorisiertes Layout, 4 Anwendungsordner-Schubladen, System-Tray-Docklets mit Akkordeon, intelligentes Akkordeon für angeheftete Apps und Fenster-Vorschaukarten.",
        "uk": "Вмикає розумний категоризований макет, 4 теки програм, системні докліти з акордеоном, розумний акордеон закріплених програм і картки перегляду вікон.",
        "ru": "Включает умную раскладку по категориям, 4 выдвижные папки приложений, системные доклеты с выдвижной панелью, умную выдвижную панель закреплённых приложений и карточки предпросмотра окон."
    },
    "Start Explorer": {
        "zh_CN": "启用探索模式",
        "it": "Avvia Explorer",
        "es": "Iniciar Explorer",
        "fr": "Démarrer en Explorer",
        "ca": "Inicia en Explorer",
        "de": "Explorer starten",
        "uk": "Запустити експлорер",
        "ru": "Начать: Исследователь"
    },
    "You can switch or customize any feature at any time in WayPlank Preferences.": {
        "zh_CN": "您可以随时在 WayPlank 首选项中切换或自定义任何功能。",
        "it": "Puoi cambiare o personalizzare qualsiasi funzione in ogni momento nelle Preferenze di WayPlank.",
        "es": "Puede cambiar o personalizar cualquier función en cualquier momento en las Preferencias de WayPlank.",
        "fr": "Vous pouvez modifier ou personnaliser n'importe quelle fonctionnalité à tout moment dans les Préférences de WayPlank.",
        "ca": "Podeu canviar o personalitzar qualsevol funció en qualsevol moment a les Preferències de WayPlank.",
        "de": "Sie können jede Funktion jederzeit in den WayPlank-Einstellungen wechseln oder anpassen.",
        "uk": "Ви можете будь-коли змінити або налаштувати будь-яку функцію в Параметрах WayPlank.",
        "ru": "Любую возможность можно переключить или настроить в любое время в параметрах WayPlank."
    },
    "Pinned Expander (» / «)": {
        "zh_CN": "固定应用展开钮 (» / «)",
        "it": "Espansore app fissate (» / «)",
        "es": "Expansor de apps ancladas (» / «)",
        "fr": "Extenseur d'apps épinglées (» / «)",
        "ca": "Expansor d'apps fixades (» / «)",
        "de": "Angeheftete-Apps-Erweiterung (» / «)",
        "uk": "Розширювач закріплених програм (» / «)",
        "ru": "Развёртывание закреплённых (» / «)"
    },
    "Hover or click to expand hidden pinned apps (Auto-Fit or Top Most Used); click « to collapse in Click-to-Expand mode": {
        "zh_CN": "悬停或点击以展开隐藏的固定应用（自动适应或最常用模式）；在“点击展开”模式下点击 « 收起",
        "it": "Passa il mouse o fai clic per espandere le app fissate nascoste (Adatta alla capacità o Più usate); fai clic su « per comprimere in modalità Clic per espandere",
        "es": "Pase el ratón o haga clic para expandir las apps ancladas ocultas (Ajuste automático o Más usadas); haga clic en « para contraer en modo Clic para expandir",
        "fr": "Survolez ou cliquez pour déployer les apps épinglées masquées (Adapter à la capacité ou Les plus utilisées) ; cliquez sur « pour réduire en mode Cliquer pour déployer",
        "ca": "Passeu el ratolí o feu clic per desplegar les apps fixades amagades (Ajusta a la capacitat o Més usades); feu clic a « per reduir en mode Clic per desplegar",
        "de": "Überfahren oder klicken, um ausgeblendete angeheftete Apps auszuklappen (Automatisch oder Meistgenutzte); im Klick-Modus auf « klicken zum Einklappen",
        "uk": "Наведіть або клацніть, щоб розгорнути приховані закріплені програми (Автопідбір або Найуживаніші); клацніть « для згортання в режимі «Клацнути для розгортання»",
        "ru": "Наведите или щёлкните, чтобы развернуть скрытые закреплённые приложения (автоподбор или самые используемые); в режиме «Развернуть по щелчку» нажмите «, чтобы свернуть"
    },
    "Load environment failed": {
        "zh_CN": "加载环境配置失败",
        "it": "Caricamento dell'ambiente non riuscito",
        "es": "Error al cargar el entorno",
        "fr": "Échec du chargement de l'environnement",
        "ca": "Ha fallat la càrrega de l'entorn",
        "de": "Laden der Umgebung fehlgeschlagen",
        "uk": "Помилка завантаження середовища",
        "ru": "Не удалось загрузить окружение"
    },
    "Defaulting partially to default config for:": {
        "zh_CN": "以下配置项已部分恢复为默认配置：",
        "it": "Ripristino parziale alla configurazione predefinita per:",
        "es": "Restableciendo parcialmente a la configuración predeterminada para:",
        "fr": "Réinitialisation partielle à la configuration par défaut pour :",
        "ca": "S'està restablint parcialment a la configuració predeterminada per a:",
        "de": "Teilweises Zurücksetzen auf die Standardkonfiguration für:",
        "uk": "Часткове скидання до типової конфігурації для:",
        "ru": "Частично применена конфигурация по умолчанию для:"
    },
    "All settings (corrupted latch-state.ini)": {
        "zh_CN": "全部设置 (latch-state.ini 已损坏)",
        "it": "Tutte le impostazioni (latch-state.ini corrotto)",
        "es": "Todos los ajustes (latch-state.ini dañado)",
        "fr": "Tous les paramètres (latch-state.ini corrompu)",
        "ca": "Tots els paràmetres (latch-state.ini malmès)",
        "de": "Alle Einstellungen (latch-state.ini beschädigt)",
        "uk": "Усі параметри (latch-state.ini пошкоджено)",
        "ru": "Все параметры (повреждён latch-state.ini)"
    },
    "Discarded corrupted or invalid dockitem:": {
        "zh_CN": "已丢弃损坏或无效的启动器项 (.dockitem)：",
        "it": "Elemento dockitem corrotto o non valido scartato:",
        "es": "Elemento dockitem dañado o no válido descartado:",
        "fr": "Élément dockitem corrompu ou invalide ignoré :",
        "ca": "S'ha descartat l'element dockitem malmès o no vàlid:",
        "de": "Beschädigtes oder ungültiges Dockitem verworfen:",
        "uk": "Відхилено пошкоджений або недійсний елемент dockitem:",
        "ru": "Отброшен повреждённый или недопустимый dockitem:"
    },
    "Click to Expand/Compress:": {
        "zh_CN": "点击展开/收起:",
        "it": "Clic per espandere/comprimere:",
        "es": "Clic para expandir/contraer:",
        "fr": "Cliquer pour développer/réduire :",
        "ca": "Clic per desplegar/replegar:",
        "de": "Klicken zum Aus-/Einklappen:",
        "uk": "Клацніть для розгортання/згортання:",
        "ru": "Развернуть/свернуть по щелчку:"
    },
    "Migrating your Plank configuration...": {
        "zh_CN": "正在迁移您的 Plank 配置...",
        "it": "Migrazione della tua configurazione Plank in corso...",
        "es": "Migrando su configuración de Plank...",
        "fr": "Migration de votre configuration Plank...",
        "ca": "S'està migrant la vostra configuració de Plank...",
        "de": "Ihre Plank-Konfiguration wird migriert...",
        "uk": "Міграція вашої конфігурації Plank...",
        "ru": "Перенос конфигурации Plank..."
    },
    "Creating your WayPlank experience...": {
        "zh_CN": "正在创建您的 WayPlank 体验...",
        "it": "Creazione della tua esperienza WayPlank...",
        "es": "Creando su experiencia WayPlank...",
        "fr": "Création de votre expérience WayPlank...",
        "ca": "S'està creant la vostra experiència WayPlank...",
        "de": "Ihre WayPlank-Umgebung wird erstellt...",
        "uk": "Створення вашого середовища WayPlank...",
        "ru": "Подготовка WayPlank..."
    },
    "Note: Please remove any custom launchers or autostart workarounds (such as GDK_BACKEND=x11) previously created to force legacy Plank to run in X11 mode on Wayland.": {
        "zh_CN": "注意：如果您之前为了在 Wayland 下强制以 X11 模式运行旧版 Plank 而创建过自定义启动器或开机自启变通方案（例如 GDK_BACKEND=x11），请将其移除。",
        "it": "Nota: rimuovi eventuali launcher personalizzati o workaround di avvio automatico (come GDK_BACKEND=x11) creati in precedenza per forzare il vecchio Plank a partire in modalità X11 su Wayland.",
        "es": "Nota: elimine cualquier lanzador personalizado o solución de inicio automático (como GDK_BACKEND=x11) creado anteriormente para forzar la ejecución del antiguo Plank en modo X11 sobre Wayland.",
        "fr": "Remarque : veuillez supprimer tout lanceur personnalisé ou contournement de démarrage automatique (tel que GDK_BACKEND=x11) créé précédemment pour forcer l'ancien Plank à s'exécuter en mode X11 sous Wayland.",
        "ca": "Nota: suprimiu qualsevol llançador personalitzat o solució d'inici automàtic (com ara GDK_BACKEND=x11) creat anteriorment per forçar l'antic Plank a executar-se en mode X11 sobre Wayland.",
        "de": "Hinweis: Bitte entfernen Sie alle benutzerdefinierten Starter oder Autostart-Workarounds (wie GDK_BACKEND=x11), die zuvor erstellt wurden, um das alte Plank im X11-Modus unter Wayland zu erzwingen.",
        "uk": "Примітка: будь ласка, видаліть будь-які власні ярлики запуску або обхідні рішення автозапуску (наприклад, GDK_BACKEND=x11), створені раніше для примусового запуску старого Plank у режимі X11 на Wayland.",
        "ru": "Примечание: удалите собственные значки запуска и обходные решения автозапуска (например, GDK_BACKEND=x11), ранее созданные для принудительного запуска старого Plank в режиме X11 под Wayland."
    },
    "Drive is no longer mounted": {
        "zh_CN": "驱动器已不再挂载",
        "it": "L'unità non è più montata",
        "es": "La unidad ya no está montada",
        "fr": "Le lecteur n'est plus monté",
        "ca": "La unitat ja no està muntada",
        "de": "Laufwerk ist nicht mehr eingehängt",
        "uk": "Диск більше не змонтовано",
        "ru": "Накопитель больше не смонтирован"
    },
    "Drive not available": {
        "zh_CN": "驱动器不可用",
        "it": "Unità non disponibile",
        "es": "Unidad no disponible",
        "fr": "Lecteur indisponible",
        "ca": "Unitat no disponible",
        "de": "Laufwerk nicht verfügbar",
        "uk": "Диск недоступний",
        "ru": "Накопитель недоступен"
    },
    "Move to _Folder": {
        "zh_CN": "移动到文件夹(_F)",
        "it": "Sposta nella _cartella",
        "es": "Mover a _carpeta",
        "fr": "Déplacer vers le _dossier",
        "ca": "Mou a la _carpeta",
        "de": "In _Ordner verschieben",
        "uk": "Перемістити до _теки",
        "ru": "Переместить в _папку"
    },
    "Add _Folder...": {
        "zh_CN": "添加文件夹(_F)...",
        "it": "Aggiungi _cartella...",
        "es": "Añadir _carpeta...",
        "fr": "Ajouter un _dossier...",
        "ca": "Afegeix una _carpeta...",
        "de": "_Ordner hinzufügen...",
        "uk": "Додати _теку...",
        "ru": "Добавить _папку..."
    },
    "Open _Dock...": {
        "zh_CN": "打开程序坞(_D)...",
        "it": "Apri _dock...",
        "es": "Abrir _dock...",
        "fr": "Ouvrir un _dock...",
        "ca": "Obre un _dock...",
        "de": "_Dock öffnen...",
        "uk": "Відкрити _панель...",
        "ru": "Открыть _док..."
    },
    "_Close This Dock": {
        "zh_CN": "关闭此程序坞(_C)",
        "it": "_Chiudi questo dock",
        "es": "_Cerrar este dock",
        "fr": "_Fermer ce dock",
        "ca": "_Tanca aquest dock",
        "de": "Dieses Dock _schließen",
        "uk": "_Закрити цю панель",
        "ru": "_Закрыть этот док"
    },
    "_Apply": {
        "zh_CN": "应用(_A)",
        "it": "_Applica",
        "es": "_Aplicar",
        "fr": "_Appliquer",
        "ca": "_Aplica",
        "de": "_Anwenden",
        "uk": "_Застосувати",
        "ru": "_Применить"
    },
    "Display": {
        "zh_CN": "显示器",
        "it": "Schermo",
        "es": "Pantalla",
        "fr": "Écran",
        "ca": "Pantalla",
        "de": "Bildschirm",
        "uk": "Дисплей",
        "ru": "Дисплей"
    },
    "Screen %d (Primary — %s %dx%d)": {
        "zh_CN": "屏幕 %d（主屏幕 — %s %dx%d）",
        "it": "Schermo %d (Principale — %s %dx%d)",
        "es": "Pantalla %d (Principal — %s %dx%d)",
        "fr": "Écran %d (Principal — %s %dx%d)",
        "ca": "Pantalla %d (Principal — %s %dx%d)",
        "de": "Bildschirm %d (Primär — %s %dx%d)",
        "uk": "Екран %d (Основний — %s %dx%d)",
        "ru": "Экран %d (основной — %s %dx%d)"
    },
    "Screen %d (%s %dx%d)": {
        "zh_CN": "屏幕 %d（%s %dx%d）",
        "it": "Schermo %d (%s %dx%d)",
        "es": "Pantalla %d (%s %dx%d)",
        "fr": "Écran %d (%s %dx%d)",
        "ca": "Pantalla %d (%s %dx%d)",
        "de": "Bildschirm %d (%s %dx%d)",
        "uk": "Екран %d (%s %dx%d)",
        "ru": "Экран %d (%s %dx%d)"
    },
    "Add Folder": {
        "zh_CN": "添加文件夹",
        "it": "Aggiungi cartella",
        "es": "Añadir carpeta",
        "fr": "Ajouter un dossier",
        "ca": "Afegeix una carpeta",
        "de": "Ordner hinzufügen",
        "uk": "Додати теку",
        "ru": "Добавить папку"
    },
    "_Add Folder": {
        "zh_CN": "添加文件夹(_A)",
        "it": "_Aggiungi cartella",
        "es": "_Añadir carpeta",
        "fr": "_Ajouter le dossier",
        "ca": "_Afegeix la carpeta",
        "de": "Ordner _hinzufügen",
        "uk": "_Додати теку",
        "ru": "_Добавить папку"
    },
    "Folder _Name:": {
        "zh_CN": "文件夹名称(_N):",
        "it": "_Nome cartella:",
        "es": "_Nombre de la carpeta:",
        "fr": "_Nom du dossier :",
        "ca": "_Nom de la carpeta:",
        "de": "Ordner_name:",
        "uk": "_Назва теки:",
        "ru": "_Имя папки:"
    },
    "e.g. Work, Tools, Projects": {
        "zh_CN": "例如：工作、工具、项目",
        "it": "es. Lavoro, Strumenti, Progetti",
        "es": "p. ej. Trabajo, Herramientas, Proyectos",
        "fr": "ex. Travail, Outils, Projets",
        "ca": "p. ex. Feina, Eines, Projectes",
        "de": "z. B. Arbeit, Werkzeuge, Projekte",
        "uk": "напр. Робота, Інструменти, Проєкти",
        "ru": "например: Работа, Инструменты, Проекты"
    },
    "Folder _Path:": {
        "zh_CN": "文件夹路径(_P):",
        "it": "_Percorso cartella:",
        "es": "_Ruta de la carpeta:",
        "fr": "_Chemin du dossier :",
        "ca": "_Camí de la carpeta:",
        "de": "Ordner_pfad:",
        "uk": "_Шлях до теки:",
        "ru": "_Путь к папке:"
    },
    "Leave empty to create inside WayPlank config": {
        "zh_CN": "留空则在 WayPlank 配置目录中创建",
        "it": "Lascia vuoto per crearla nella configurazione di WayPlank",
        "es": "Déjelo vacío para crearla dentro de la configuración de WayPlank",
        "fr": "Laisser vide pour créer dans la configuration de WayPlank",
        "ca": "Deixeu-ho buit per crear-la dins la configuració de WayPlank",
        "de": "Leer lassen, um im WayPlank-Konfigurationsordner zu erstellen",
        "uk": "Залиште порожнім, щоб створити у конфігурації WayPlank",
        "ru": "Оставьте пустым, чтобы создать внутри конфигурации WayPlank"
    },
    "_Browse...": {
        "zh_CN": "浏览(_B)...",
        "it": "_Sfoglia...",
        "es": "_Examinar...",
        "fr": "_Parcourir...",
        "ca": "_Navega...",
        "de": "_Durchsuchen...",
        "uk": "_Огляд...",
        "ru": "_Обзор..."
    },
    "Target:": {
        "zh_CN": "目标:",
        "it": "Destinazione:",
        "es": "Destino:",
        "fr": "Cible :",
        "ca": "Destinació:",
        "de": "Ziel:",
        "uk": "Призначення:",
        "ru": "Назначение:"
    },
    "Enter a folder name (or select a folder path).": {
        "zh_CN": "请输入文件夹名称（或选择文件夹路径）。",
        "it": "Inserisci un nome per la cartella (o seleziona un percorso).",
        "es": "Introduzca un nombre de carpeta (o seleccione una ruta).",
        "fr": "Saisissez un nom de dossier (ou sélectionnez un chemin).",
        "ca": "Introduïu un nom de carpeta (o seleccioneu un camí).",
        "de": "Geben Sie einen Ordnernamen ein (oder wählen Sie einen Ordnerpfad).",
        "uk": "Введіть назву теки (або виберіть шлях до теки).",
        "ru": "Введите имя папки (или выберите путь к папке)."
    },
    "Select Folder Location": {
        "zh_CN": "选择文件夹位置",
        "it": "Seleziona posizione cartella",
        "es": "Seleccionar ubicación de la carpeta",
        "fr": "Sélectionner l'emplacement du dossier",
        "ca": "Seleccioneu la ubicació de la carpeta",
        "de": "Ordnerpfad auswählen",
        "uk": "Вибрати розташування теки",
        "ru": "Выбор расположения папки"
    },
    "_Select": {
        "zh_CN": "选择(_S)",
        "it": "_Seleziona",
        "es": "_Seleccionar",
        "fr": "_Sélectionner",
        "ca": "_Selecciona",
        "de": "_Auswählen",
        "uk": "_Вибрати",
        "ru": "_Выбрать"
    },
    "Open Dock": {
        "zh_CN": "打开程序坞",
        "it": "Apri dock",
        "es": "Abrir dock",
        "fr": "Ouvrir un dock",
        "ca": "Obre un dock",
        "de": "Dock öffnen",
        "uk": "Відкрити панель",
        "ru": "Открыть док"
    },
    "_Open Dock": {
        "zh_CN": "打开程序坞(_O)",
        "it": "_Apri dock",
        "es": "_Abrir dock",
        "fr": "_Ouvrir le dock",
        "ca": "_Obre el dock",
        "de": "Dock _öffnen",
        "uk": "_Відкрити панель",
        "ru": "_Открыть док"
    },
    "_Dock Slot:": {
        "zh_CN": "程序坞槽位(_D):",
        "it": "Slot _dock:",
        "es": "Ranura del _dock:",
        "fr": "Emplacement du _dock :",
        "ca": "Ranura del _dock:",
        "de": "_Dock-Slot:",
        "uk": "Слот _панелі:",
        "ru": "_Слот дока:"
    },
    "Dock %d (%s — saved config)": {
        "zh_CN": "程序坞 %d（%s — 已保存配置）",
        "it": "Dock %d (%s — configurazione salvata)",
        "es": "Dock %d (%s — configuración guardada)",
        "fr": "Dock %d (%s — configuration enregistrée)",
        "ca": "Dock %d (%s — configuració desada)",
        "de": "Dock %d (%s — gespeicherte Konfiguration)",
        "uk": "Панель %d (%s — збережена конфігурація)",
        "ru": "Док %d (%s — сохранённая конфигурация)"
    },
    "Dock %d (%s)": {
        "zh_CN": "程序坞 %d（%s）",
        "it": "Dock %d (%s)",
        "es": "Dock %d (%s)",
        "fr": "Dock %d (%s)",
        "ca": "Dock %d (%s)",
        "de": "Dock %d (%s)",
        "uk": "Панель %d (%s)",
        "ru": "Док %d (%s)"
    },
    "_Screen:": {
        "zh_CN": "屏幕(_S):",
        "it": "_Schermo:",
        "es": "_Pantalla:",
        "fr": "_Écran :",
        "ca": "_Pantalla:",
        "de": "_Bildschirm:",
        "uk": "_Екран:",
        "ru": "_Экран:"
    },
    "Screen %d (Multi-seat / Offline)": {
        "zh_CN": "屏幕 %d（多席位 / 离线）",
        "it": "Schermo %d (Multi-seat / Disconnesso)",
        "es": "Pantalla %d (Multiasiento / Sin conexión)",
        "fr": "Écran %d (Multi-poste / Hors ligne)",
        "ca": "Pantalla %d (Multiseient / Fora de línia)",
        "de": "Bildschirm %d (Multi-Seat / Offline)",
        "uk": "Екран %d (Мультисіт / Офлайн)",
        "ru": "Экран %d (многоместный режим / отключён)"
    },
    "_Position:": {
        "zh_CN": "位置(_P):",
        "it": "_Posizione:",
        "es": "_Posición:",
        "fr": "_Position :",
        "ca": "_Posició:",
        "de": "_Position:",
        "uk": "_Розташування:",
        "ru": "_Положение:"
    },
    "Maximum number of docks (4) already active.": {
        "zh_CN": "已达到最大活动程序坞数量（4）。",
        "it": "Numero massimo di dock attivi (4) già raggiunto.",
        "es": "Ya se ha alcanzado el número máximo de docks activos (4).",
        "fr": "Le nombre maximal de docks actifs (4) est déjà atteint.",
        "ca": "Ja s'ha assolit el nombre màxim de docks actius (4).",
        "de": "Maximale Anzahl aktiver Docks (4) bereits erreicht.",
        "uk": "Уже досягнуто максимальної кількості активних панелей (4).",
        "ru": "Уже активно максимальное число доков (4)."
    },
    "Another active dock already uses this Screen and Position.": {
        "zh_CN": "另一个活动程序坞已占用了此屏幕和位置。",
        "it": "Un altro dock attivo utilizza già questo schermo e questa posizione.",
        "es": "Otro dock activo ya utiliza esta pantalla y posición.",
        "fr": "Un autre dock actif utilise déjà cet écran et cette position.",
        "ca": "Un altre dock actiu ja utilitza aquesta pantalla i posició.",
        "de": "Ein anderes aktives Dock verwendet diesen Bildschirm und diese Position bereits.",
        "uk": "Інша активна панель уже використовує цей екран і розташування.",
        "ru": "Этот экран и положение уже заняты другим активным доком."
    },
    "Saved configuration found for '%s' — will re-open with all pinned items intact.": {
        "zh_CN": "找到“%s”的已保存配置 — 将保留所有固定项目重新打开。",
        "it": "Trovata configurazione salvata per '%s' — verrà riaperto con tutti gli elementi fissati intatti.",
        "es": "Se encontró una configuración guardada para '%s' — se volverá a abrir con todos los elementos anclados intactos.",
        "fr": "Configuration enregistrée trouvée pour « %s » — réouverture avec tous les éléments épinglés intacts.",
        "ca": "S'ha trobat una configuració desada per a '%s' — es tornarà a obrir amb tots els elements fixats intactes.",
        "de": "Gespeicherte Konfiguration für „%s“ gefunden — wird mit allen angehefteten Elementen unverändert wiedergeöffnet.",
        "uk": "Знайдено збережену конфігурацію для «%s» — панель буде відкрито з усіма закріпленими елементами.",
        "ru": "Найдена сохранённая конфигурация для «%s» — док откроется со всеми закреплёнными элементами."
    },
    "Will launch '%s' immediately without repeating onboarding.": {
        "zh_CN": "将立即启动“%s”，无需重复首次引导。",
        "it": "Avvierà '%s' immediatamente senza ripetere la configurazione iniziale.",
        "es": "Iniciará '%s' inmediatamente sin repetir la configuración inicial.",
        "fr": "Lancera « %s » immédiatement sans répéter l'assistant de premier démarrage.",
        "ca": "Iniciarà '%s' immediatament sense repetir la configuració inicial.",
        "de": "Startet „%s“ sofort ohne die Ersteinrichtung zu wiederholen.",
        "uk": "Негайно запустить «%s» без повторення початкового налаштування.",
        "ru": "«%s» будет запущен сразу, без повторного первоначального знакомства."
    },
    "Delete dock '%s'?": {
        "zh_CN": "确定删除程序坞“%s”吗？",
        "it": "Eliminare il dock '%s'?",
        "es": "¿Eliminar el dock '%s'?",
        "fr": "Supprimer le dock « %s » ?",
        "ca": "Voleu suprimir el dock '%s'?",
        "de": "Dock „%s“ löschen?",
        "uk": "Видалити панель «%s»?",
        "ru": "Удалить док «%s»?"
    },
    "Delete Dock": {
        "zh_CN": "删除程序坞",
        "it": "Elimina dock",
        "es": "Eliminar dock",
        "fr": "Supprimer le dock",
        "ca": "Suprimeix el dock",
        "de": "Dock löschen",
        "uk": "Видалити панель",
        "ru": "Удалить док"
    },
    "This will close '%s' and permanently remove its configuration and pinned item list.": {
        "zh_CN": "这将关闭“%s”并永久删除其配置和固定项目列表。",
        "it": "Questo chiuderà '%s' ed eliminerà permanentemente la sua configurazione e l'elenco degli elementi fissati.",
        "es": "Esto cerrará '%s' y eliminará permanentemente su configuración y lista de elementos anclados.",
        "fr": "Ceci fermera « %s » et supprimera définitivement sa configuration et sa liste d'éléments épinglés.",
        "ca": "Això tancarà '%s' i suprimirà permanentment la seva configuració i llista d'elements fixats.",
        "de": "Dies schließt „%s“ und entfernt dauerhaft dessen Konfiguration und angeheftete Elemente.",
        "uk": "Це закриє «%s» і назавжди видалить її конфігурацію та список закріплених елементів.",
        "ru": "Док «%s» будет закрыт, а его конфигурация и список закреплённых элементов — удалены безвозвратно."
    },
    "_Delete Dock": {
        "zh_CN": "删除程序坞(_D)",
        "it": "_Elimina dock",
        "es": "_Eliminar dock",
        "fr": "_Supprimer le dock",
        "ca": "_Suprimeix el dock",
        "de": "Dock _löschen",
        "uk": "_Видалити панель",
        "ru": "_Удалить док"
    },
    "Move to _Dock": {
        "zh_CN": "移动到程序坞(_D)",
        "it": "Sposta sul _dock",
        "es": "Mover al _dock",
        "fr": "Déplacer vers le _dock",
        "ca": "Mou al _dock",
        "de": "In _Dock verschieben",
        "uk": "Перемістити на _панель",
        "ru": "Переместить в _док"
    },
    "Screen %d": {
        "zh_CN": "屏幕 %d",
        "it": "Schermo %d",
        "es": "Pantalla %d",
        "fr": "Écran %d",
        "ca": "Pantalla %d",
        "de": "Bildschirm %d",
        "uk": "Екран %d",
        "ru": "Экран %d"
    },
    "Hide and close this dock while keeping all of its pinned items and screen settings for later": {
        "zh_CN": "隐藏并关闭此程序坞，同时保留其所有固定项目和屏幕设置以供日后使用",
        "it": "Nasconde e chiude questo dock mantenendo tutti gli elementi fissati e le impostazioni schermo per dopo",
        "es": "Oculta y cierra este dock conservando todos sus elementos anclados y ajustes de pantalla para más tarde",
        "fr": "Masque et ferme ce dock tout en conservant tous ses éléments épinglés et paramètres d'écran pour plus tard",
        "ca": "Amaga i tanca aquest dock conservant tots els elements fixats i la configuració de pantalla per a més endavant",
        "de": "Blendet dieses Dock aus und schließt es, behält aber alle angehefteten Elemente und Bildschirmeinstellungen bei",
        "uk": "Приховує й закриває цю панель, зберігаючи всі закріплені елементи та налаштування екрана на майбутнє",
        "ru": "Скрыть и закрыть этот док, сохранив все его закреплённые элементы и параметры экрана на будущее"
    },
    "_Delete This Dock...": {
        "zh_CN": "删除此程序坞(_D)...",
        "it": "_Elimina questo dock...",
        "es": "_Eliminar este dock...",
        "fr": "_Supprimer ce dock...",
        "ca": "_Suprimeix aquest dock...",
        "de": "Dieses Dock _löschen...",
        "uk": "_Видалити цю панель...",
        "ru": "_Удалить этот док..."
    },
    "Permanently remove this dock and delete its pinned item configuration": {
        "zh_CN": "永久移除此程序坞并删除其固定项目配置",
        "it": "Rimuove permanentemente questo dock ed elimina la configurazione dei suoi elementi fissati",
        "es": "Elimina permanentemente este dock y borra su configuración de elementos anclados",
        "fr": "Supprime définitivement ce dock et efface sa configuration d'éléments épinglés",
        "ca": "Suprimeix permanentment aquest dock i esborra la configuració dels seus elements fixats",
        "de": "Entfernt dieses Dock dauerhaft und löscht seine Konfiguration angehefteter Elemente",
        "uk": "Назавжди видаляє цю панель та її конфігурацію закріплених елементів",
        "ru": "Безвозвратно удалить этот док и конфигурацию его закреплённых элементов"
    },
    "Screen %d (Disconnected)": {
        "zh_CN": "屏幕 %d（已断开）",
        "it": "Schermo %d (Disconnesso)",
        "es": "Pantalla %d (Desconectada)",
        "fr": "Écran %d (Déconnecté)",
        "ca": "Pantalla %d (Desconnectada)",
        "de": "Bildschirm %d (Getrennt)",
        "uk": "Екран %d (Від'єднано)",
        "ru": "Экран %d (отключён)"
    },
    "Automatically display the dock on the primary monitor; disable to choose a logical multi-seat screen index": {
        "zh_CN": "自动在主显示器上显示程序坞；禁用以选择逻辑多席位屏幕索引",
        "it": "Mostra automaticamente il dock sul monitor principale; disattiva per scegliere un indice schermo logico multi-seat",
        "es": "Muestra automáticamente el dock en el monitor principal; desactívelo para elegir un índice lógico de pantalla multiasiento",
        "fr": "Afficher automatiquement le dock sur l'écran principal ; désactiver pour choisir un index d'écran logique multi-poste",
        "ca": "Mostra automàticament el dock al monitor principal; desactiveu-ho per triar un índex lògic de pantalla multiseient",
        "de": "Zeigt das Dock automatisch auf dem primären Monitor an; deaktivieren, um einen logischen Multi-Seat-Bildschirmindex zu wählen",
        "uk": "Автоматично показувати панель на основному моніторі; вимкніть, щоб вибрати логічний індекс екрана мультисіту",
        "ru": "Автоматически показывать док на основном мониторе; отключите, чтобы выбрать логический номер экрана в многоместной конфигурации"
    },
    "Smart Accordion:": {
        "zh_CN": "智能手风琴:",
        "it": "Fisarmonica intelligente:",
        "es": "Acordeón inteligente:",
        "fr": "Accordéon intelligent :",
        "ca": "Acordió intel·ligent:",
        "de": "Intelligentes Akkordeon:",
        "uk": "Розумний акордеон:"
    },
    "Hide the least used items behind an expander. Auto-Fit keeps as many as fit on screen, Top Most Used keeps the N most used. Running apps, folders with running apps, urgent apps and items marked Keep Always Visible always stay": {
        "zh_CN": "将最少使用的项目隐藏在展开按钮后。自动适应尽可能保留屏幕可容纳的项目，最常使用保留最常用的 N 项。正在运行的应用、包含运行中应用的文件夹、需要关注的应用以及标记为始终显示的项目会一直保留",
        "it": "Nasconde gli elementi meno usati dietro un pulsante di espansione. Auto-Fit mantiene quanti ne entrano sullo schermo, Top Most Used mantiene gli N più usati. App in esecuzione, cartelle con app attive, app urgenti ed elementi segnati Mantieni sempre visibile restano sempre",
        "es": "Oculta los elementos menos usados tras un botón desplegable. Autoajuste mantiene tantos como quepan en pantalla, Más usados mantiene los N más usados. Las aplicaciones en ejecución, carpetas con aplicaciones activas, aplicaciones urgentes y elementos marcados Mantener siempre visible permanecen siempre",
        "fr": "Masque les éléments les moins utilisés derrière un bouton d'expansion. Ajustement auto conserve autant d'éléments que l'écran peut en afficher, Les plus utilisés garde les N plus utilisés. Les applications en cours, dossiers contenant des applications actives, applications urgentes et éléments marqués Toujours visible restent toujours",
        "ca": "Amaga els elements menys usats darrere d'un botó desplegable. Autoajust manté tants com càpiguen en pantalla, Més usats manté els N més usats. Les aplicacions en execució, carpetes amb aplicacions actives, aplicacions urgents i elements marcats Mantén sempre visible resten sempre",
        "de": "Blendet die am seltensten verwendeten Elemente hinter einer Erweiterung aus. Auto-Fit behält so viele wie auf den Bildschirm passen, Meistgenutzte behält die N häufigsten. Laufende Apps, Ordner mit laufenden Apps, dringende Apps und als Immer sichtbar markierte Elemente bleiben immer sichtbar",
        "uk": "Приховує найрідше використовувані елементи за кнопкою розгортання. Автопідбір залишає стільки, скільки вміщується на екрані, Найуживаніші залишає N найпопулярніших. Запущені програми, теки із запущеними програмами, термінові програми та елементи з позначкою Завжди видимий залишаються завжди",
        "ru": "Скрывать наименее используемые элементы за кнопкой развёртывания. «Автоподбор» оставляет столько, сколько помещается на экране, «Самые используемые» — N самых используемых. Запущенные приложения, папки с запущенными приложениями, срочные приложения и элементы с отметкой «Всегда видимый» остаются всегда"
    },
    "Number of most used items kept visible": {
        "zh_CN": "保持可见的最常用项目数量",
        "it": "Numero di elementi più usati mantenuti visibili",
        "es": "Número de elementos más usados que permanecen visibles",
        "fr": "Nombre d'éléments les plus utilisés maintenus visibles",
        "ca": "Nombre d'elements més usats que romanen visibles",
        "de": "Anzahl der meistgenutzten Elemente, die sichtbar bleiben",
        "uk": "Кількість найуживаніших елементів, що залишаються видимими",
        "ru": "Число самых используемых элементов, остающихся видимыми"
    },
    "Expand accordions only when clicking the expander instead of on hover": {
        "zh_CN": "仅在点击展开按钮时展开手风琴，而非悬停时展开",
        "it": "Espandi le fisarmoniche solo cliccando sul pulsante di espansione anziché al passaggio del mouse",
        "es": "Expandir los acordeones solo al hacer clic en el botón desplegable en lugar de al pasar el cursor",
        "fr": "Déplier les accordéons uniquement en cliquant sur le bouton plutôt qu'au survol",
        "ca": "Desplega els acordions només en fer clic al botó en lloc de passar-hi el cursor",
        "de": "Akkordeons nur beim Klicken auf die Erweiterung statt beim Überfahren ausklappen",
        "uk": "Розгортати акордеони лише після натискання на кнопку замість наведення курсора",
        "ru": "Разворачивать панели только по щелчку на кнопке развёртывания, а не при наведении"
    },
    "Delay before collapsing accordions": {
        "zh_CN": "折叠手风琴前的延迟",
        "it": "Ritardo prima di richiudere le fisarmoniche",
        "es": "Retraso antes de contraer los acordeones",
        "fr": "Délai avant de replier les accordéons",
        "ca": "Retard abans de plegar els acordions",
        "de": "Verzögerung vor dem Einklappen der Akkordeons",
        "uk": "Затримка перед згортанням акордеонів",
        "ru": "Задержка перед сворачиванием выдвижных панелей"
    },
    "Collapse hidden items": {
        "zh_CN": "折叠隐藏的项目",
        "it": "Comprimi elementi nascosti",
        "es": "Contraer elementos ocultos",
        "fr": "Replier les éléments masqués",
        "ca": "Plega els elements ocults",
        "de": "Ausgeblendete Elemente einklappen",
        "uk": "Згорнути приховані елементи",
        "ru": "Свернуть скрытые элементы"
    },
    "Hidden items: %d": {
        "zh_CN": "已隐藏项目: %d",
        "it": "Elementi nascosti: %d",
        "es": "Elementos ocultos: %d",
        "fr": "Éléments masqués : %d",
        "ca": "Elements ocults: %d",
        "de": "Ausgeblendete Elemente: %d",
        "uk": "Приховані елементи: %d",
        "ru": "Скрытые элементы: %d"
    },
    "Accordion (Pinned):": {
        "zh_CN": "手风琴 (固定):",
        "it": "Fisarmonica (Fissate):",
        "es": "Acordeón (Fijadas):",
        "fr": "Accordéon (Épinglées) :",
        "ca": "Acordió (Fixades):",
        "de": "Akkordeon (Angeheftet):",
        "uk": "Акордеон (Закріплені):",
        "ru": "Выдвижная панель (закреплённые):"
    },
    "Accordion (Docklets):": {
        "zh_CN": "手风琴 (插件):",
        "it": "Fisarmonica (Docklet):",
        "es": "Acordeón (Docklets):",
        "fr": "Accordéon (Docklets) :",
        "ca": "Acordió (Docklets):",
        "de": "Akkordeon (Docklets):",
        "uk": "Акордеон (Доклети):",
        "ru": "Выдвижная панель (доклеты):"
    },
    "Accordion (All):": {
        "zh_CN": "手风琴 (全部):",
        "it": "Fisarmonica (Tutti):",
        "es": "Acordeón (Todos):",
        "fr": "Accordéon (Tous) :",
        "ca": "Acordió (Tots):",
        "de": "Akkordeon (Alle):",
        "uk": "Акордеон (Усі):",
        "ru": "Выдвижная панель (все):"
    },
    "Accordion (N/A):": {
        "zh_CN": "手风琴 (不适用):",
        "it": "Fisarmonica (N/D):",
        "es": "Acordeón (N/D):",
        "fr": "Accordéon (S/O) :",
        "ca": "Acordió (N/D):",
        "de": "Akkordeon (k. A.):",
        "uk": "Акордеон (Н/Д):",
        "ru": "Выдвижная панель (н/д):"
    },
    "Hide the least used docklets behind an expander in Categorized mode. Auto-Fit keeps as many as fit on screen, Top Most Used keeps the N most used. Docklets marked Keep Always Visible always stay": {
        "zh_CN": "在分类模式下将最少使用的插件隐藏在展开按钮后。自动适应尽可能保留屏幕可容纳的插件，最常使用保留最常用的 N 个插件。标记为始终显示的插件会一直保留",
        "it": "Nasconde i docklet meno usati dietro un pulsante di espansione in modalità categorizzata. Auto-Fit mantiene quanti ne entrano sullo schermo, Top Most Used mantiene gli N più usati. I docklet segnati Mantieni sempre visibile restano sempre",
        "es": "Oculta los docklets menos usados tras un botón desplegable en modo categorizado. Autoajuste mantiene tantos como quepan en pantalla, Más usados mantiene los N más usados. Los docklets marcados Mantener siempre visible permanecen siempre",
        "fr": "Masque les docklets les moins utilisés derrière un bouton d'expansion en mode catégorisé. Ajustement auto conserve autant de docklets que l'écran peut en afficher, Les plus utilisés garde les N plus utilisés. Les docklets marqués Toujours visible restent toujours",
        "ca": "Amaga els docklets menys usats darrere d'un botó desplegable en mode categoritzat. Autoajust manté tants com càpiguen en pantalla, Més usats manté els N més usats. Els docklets marcats Mantén sempre visible resten sempre",
        "de": "Blendet im kategorisierten Modus die am seltensten verwendeten Docklets hinter einer Erweiterung aus. Auto-Fit behält so viele wie auf den Bildschirm passen, Meistgenutzte behält die N häufigsten. Als Immer sichtbar markierte Docklets bleiben immer sichtbar",
        "uk": "Приховує найрідше використовувані доклети за кнопкою розгортання в категорізованому режимі. Автопідбір залишає стільки, скільки вміщується на екрані, Найуживаніші залишає N найпопулярніших. Доклети з позначкою Завжди видимий залишаються завжди",
        "ru": "Скрывать наименее используемые доклеты за кнопкой развёртывания в режиме категорий. «Автоподбор» оставляет столько, сколько помещается на экране, «Самые используемые» — N самых используемых. Доклеты с отметкой «Всегда видимый» остаются всегда"
    },
    "Number of most used docklets kept visible": {
        "zh_CN": "保持可见的最常用插件数量",
        "it": "Numero di docklet più usati mantenuti visibili",
        "es": "Número de docklets más usados que permanecen visibles",
        "fr": "Nombre de docklets les plus utilisés maintenus visibles",
        "ca": "Nombre de docklets més usats que romanen visibles",
        "de": "Anzahl der meistgenutzten Docklets, die sichtbar bleiben",
        "uk": "Кількість найуживаніших доклетів, що залишаються видимими",
        "ru": "Число самых используемых доклетов, остающихся видимыми"
    },
    "Collapse docklets": {
        "zh_CN": "折叠插件",
        "it": "Comprimi docklet",
        "es": "Contraer docklets",
        "fr": "Replier les docklets",
        "ca": "Plega els docklets",
        "de": "Docklets einklappen",
        "uk": "Згорнути доклети",
        "ru": "Свернуть доклеты"
    },
    "Hidden docklets: %d": {
        "zh_CN": "已隐藏插件: %d",
        "it": "Docklet nascosti: %d",
        "es": "Docklets ocultos: %d",
        "fr": "Docklets masqués : %d",
        "ca": "Docklets ocults: %d",
        "de": "Ausgeblendete Docklets: %d",
        "uk": "Приховані доклети: %d",
        "ru": "Скрытые доклеты: %d"
    },
    "Applications Menu": {
        "zh_CN": "应用程序菜单",
        "it": "Menu applicazioni",
        "es": "Menú de aplicaciones",
        "fr": "Menu des applications",
        "ca": "Menú d'aplicacions",
        "de": "Anwendungsmenü",
        "uk": "Меню програм",
        "ru": "Меню приложений"
    },
    "A_pplications Menu": {
        "zh_CN": "应用程序菜单(_P)",
        "it": "Menu a_pplicazioni",
        "es": "Menú de a_plicaciones",
        "fr": "Menu des a_pplications",
        "ca": "Menú d'a_plicacions",
        "de": "_Anwendungsmenü",
        "uk": "Меню _програм",
        "ru": "Меню _приложений"
    },
    "Settings": {
        "zh_CN": "设置",
        "it": "Impostazioni",
        "es": "Configuración",
        "fr": "Paramètres",
        "ca": "Configuració",
        "de": "Einstellungen",
        "uk": "Налаштування",
        "ru": "Настройки"
    },
    "Sound & Video": {
        "zh_CN": "影音",
        "it": "Audio e video",
        "es": "Sonido y vídeo",
        "fr": "Son et vidéo",
        "ca": "So i vídeo",
        "de": "Audio und Video",
        "uk": "Звук і відео",
        "ru": "Аудио и видео"
    },
    "Universal Access": {
        "zh_CN": "辅助功能",
        "it": "Accesso universale",
        "es": "Acceso universal",
        "fr": "Accès universel",
        "ca": "Accés universal",
        "de": "Barrierefreiheit",
        "uk": "Спеціальні можливості",
        "ru": "Специальные возможности"
    },
    "Programming": {
        "zh_CN": "编程",
        "it": "Programmazione",
        "es": "Programación",
        "fr": "Programmation",
        "ca": "Programació",
        "de": "Entwicklung",
        "uk": "Програмування",
        "ru": "Программирование"
    },
    "Education": {
        "zh_CN": "教育",
        "it": "Istruzione",
        "es": "Educación",
        "fr": "Éducation",
        "ca": "Educació",
        "de": "Bildung",
        "uk": "Освіта",
        "ru": "Образование"
    },
    "Graphics": {
        "zh_CN": "图形",
        "it": "Grafica",
        "es": "Gráficos",
        "fr": "Graphisme",
        "ca": "Gràfics",
        "de": "Grafik",
        "uk": "Графіка",
        "ru": "Графика"
    },
    "System Tools": {
        "zh_CN": "系统工具",
        "it": "Strumenti di sistema",
        "es": "Herramientas del sistema",
        "fr": "Outils système",
        "ca": "Eines del sistema",
        "de": "Systemwerkzeuge",
        "uk": "Системні інструменти",
        "ru": "Системные"
    },
    "Accessories": {
        "zh_CN": "附件",
        "it": "Accessori",
        "es": "Accesorios",
        "fr": "Accessoires",
        "ca": "Accessoris",
        "de": "Zubehör",
        "uk": "Стандартні",
        "ru": "Стандартные"
    },
    "No applications available": {
        "zh_CN": "没有可用的应用程序",
        "it": "Nessuna applicazione disponibile",
        "es": "No hay aplicaciones disponibles",
        "fr": "Aucune application disponible",
        "ca": "No hi ha aplicacions disponibles",
        "de": "Keine Anwendungen verfügbar",
        "uk": "Немає доступних програм",
        "ru": "Нет доступных приложений"
    },
    "System Tray": {
        "zh_CN": "系统托盘",
        "it": "Vassoio di sistema",
        "es": "Bandeja del sistema",
        "fr": "Barre d'état système",
        "ca": "Safata del sistema",
        "de": "System-Tray",
        "uk": "Системний лоток",
        "ru": "Системный лоток"
    },
    "Show tray icons of applications (StatusNotifierItem) as docklets": {
        "zh_CN": "将应用程序的托盘图标 (StatusNotifierItem) 显示为插件",
        "it": "Mostra le icone delle applicazioni nel vassoio (StatusNotifierItem) come docklet",
        "es": "Mostrar los iconos de bandeja de las aplicaciones (StatusNotifierItem) como docklets",
        "fr": "Afficher les icônes de la barre d'état des applications (StatusNotifierItem) comme docklets",
        "ca": "Mostra les icones de safata de les aplicacions (StatusNotifierItem) com a docklets",
        "de": "Tray-Symbole von Anwendungen (StatusNotifierItem) als Docklets anzeigen",
        "uk": "Показувати піктограми програм у лотку (StatusNotifierItem) як докліти",
        "ru": "Показывать значки приложений в системном лотке (StatusNotifierItem) как доклеты"
    },
    "Tray Icon Size (%):": {
        "zh_CN": "托盘图标大小 (%):",
        "it": "Dimensione icone vassoio (%):",
        "es": "Tamaño de iconos de bandeja (%):",
        "fr": "Taille des icônes de la barre d'état (%) :",
        "ca": "Mida de les icones de safata (%):",
        "de": "Tray-Symbolgröße (%):",
        "uk": "Розмір піктограм лотка (%):",
        "ru": "Размер значков лотка (%):"
    },
    "Tray Icon": {
        "zh_CN": "托盘图标",
        "it": "Icona del vassoio",
        "es": "Icono de bandeja",
        "fr": "Icône de la barre d'état",
        "ca": "Icona de safata",
        "de": "Tray-Symbol",
        "uk": "Піктограма лотка",
        "ru": "Значок лотка"
    },
    "Loading HD...": {
        "zh_CN": "正在加载高清地图...",
        "it": "Caricamento HD...",
        "es": "Cargando HD...",
        "fr": "Chargement HD...",
        "ca": "Carregant HD...",
        "de": "HD wird geladen...",
        "uk": "Завантаження HD...",
        "ru": "Загрузка HD..."
    },
    "Loading Cities...": {
        "zh_CN": "正在加载城市...",
        "it": "Caricamento città...",
        "es": "Cargando ciudades...",
        "fr": "Chargement des villes...",
        "ca": "Carregant ciutats...",
        "de": "Städte werden geladen...",
        "uk": "Завантаження міст...",
        "ru": "Загрузка городов..."
    },
    "Zoom In": {
        "zh_CN": "放大",
        "it": "Ingrandisci",
        "es": "Acercar",
        "fr": "Zoom avant",
        "ca": "Amplia",
        "de": "Vergrößern",
        "uk": "Збільшити",
        "ru": "Увеличить"
    },
    "Zoom Out": {
        "zh_CN": "缩小",
        "it": "Riduci",
        "es": "Alejar",
        "fr": "Zoom arrière",
        "ca": "Redueix",
        "de": "Verkleinern",
        "uk": "Зменшити",
        "ru": "Уменьшить"
    },
    "Center on Home": {
        "zh_CN": "居中显示所在地",
        "it": "Centra su Home",
        "es": "Centrar en Home",
        "fr": "Centrer sur le domicile",
        "ca": "Centra a l'inici",
        "de": "Auf Heimat zentrieren",
        "uk": "Центрувати на домі",
        "ru": "Центрировать на доме"
    },
    "Auto": {
        "zh_CN": "自动",
        "it": "Auto",
        "es": "Auto",
        "fr": "Auto",
        "ca": "Auto",
        "de": "Auto",
        "uk": "Авто",
        "ru": "Авто"
    },
    "Click any city or point on the map to set your weather location • Scroll/Pinch to zoom": {
        "zh_CN": "点击地图上的任意城市或位置以设置天气地点 • 滚轮/捏合缩放",
        "it": "Fai clic su una città o un punto della mappa per impostare la località meteo • Scorri/Pizzica per zoomare",
        "es": "Haz clic en cualquier ciudad o punto del mapa para fijar tu ubicación meteorológica • Rueda/Pellizco para hacer zoom",
        "fr": "Cliquez sur une ville ou un point de la carte pour définir votre lieu météo • Molette/Pincement pour zoomer",
        "ca": "Feu clic a qualsevol ciutat o punt del mapa per definir la ubicació meteorològica • Roda/Pessic per fer zoom",
        "de": "Klicken Sie auf eine Stadt oder einen Punkt auf der Karte, um Ihren Wetterstandort festzulegen • Scrollen/Pinch zum Zoomen",
        "uk": "Натисніть на будь-яке місто чи точку на карті, щоб встановити місце погоди • Прокручування/щипок для масштабування",
        "ru": "Нажмите на любой город или точку на карте, чтобы задать местоположение погоды • Прокрутка/щипок для масштаба"
    },
    "Isobars & Pressure (H/L)": {
        "zh_CN": "等压线与气压中心 (H/L)",
        "it": "Isobare e Pressione (H/L)",
        "es": "Isobaras y Presión (H/L)",
        "fr": "Isobares et Pression (H/L)",
        "ca": "Isòbares i Pressió (H/L)",
        "de": "Isobaren & Luftdruck (H/L)",
        "uk": "Ізобари та тиск (H/L)",
        "ru": "Изобары и давление (H/L)"
    },
    "Loading radar...": {
        "zh_CN": "正在加载雷达...",
        "it": "Caricamento radar...",
        "es": "Cargando radar...",
        "fr": "Chargement du radar...",
        "ca": "Carregant radar...",
        "de": "Radar wird geladen...",
        "uk": "Завантаження радара...",
        "ru": "Загрузка радара..."
    },
    "Open Interactive Weather Map (H/L Pressure, Radar, Wind & Location)": {
        "zh_CN": "打开交互式天气地图（高低气压、雷达、风向与定位）",
        "it": "Apri Mappa Meteo Interattiva (Pressione H/L, Radar, Vento e Località)",
        "es": "Abrir Mapa Meteorológico Interactivo (Presión H/L, Radar, Viento y Ubicación)",
        "fr": "Ouvrir la carte météo interactive (Pression H/L, Radar, Vent et Lieu)",
        "ca": "Obre el Mapa Meteorològic Interactiu (Pressió H/L, Radar, Vent i Ubicació)",
        "de": "Interaktive Wetterkarte öffnen (H/L-Druck, Radar, Wind & Standort)",
        "uk": "Відкрити інтерактивну карту погоди (тиск H/L, радар, вітер і місце)",
        "ru": "Открыть интерактивную карту погоды (давление H/L, радар, ветер и место)"
    },
    "Precipitation Radar & Clouds": {
        "zh_CN": "降水雷达与云层",
        "it": "Radar Precipitazioni e Nuvole",
        "es": "Radar de Precipitaciones y Nubes",
        "fr": "Radar des précipitations et nuages",
        "ca": "Radar de Precipitacions i Núvols",
        "de": "Niederschlagsradar & Wolken",
        "uk": "Радар опадів та хмарність",
        "ru": "Радар осадков и облачность"
    },
    "Radar": {
        "zh_CN": "雷达",
        "it": "Radar",
        "es": "Radar",
        "fr": "Radar",
        "ca": "Radar",
        "de": "Radar",
        "uk": "Радар",
        "ru": "Радар"
    },
    "Search any city or town worldwide online...": {
        "zh_CN": "在线搜索全球任意城市或乡镇...",
        "it": "Cerca online qualsiasi città o comune nel mondo...",
        "es": "Buscar cualquier ciudad o pueblo del mundo en línea...",
        "fr": "Rechercher n'importe quelle ville ou commune dans le monde en ligne...",
        "ca": "Cerca en línia qualsevol ciutat o municipi del món...",
        "de": "Weltweit online nach beliebigen Städten oder Orten suchen...",
        "uk": "Пошук будь-якого міста чи селища у світі онлайн...",
        "ru": "Поиск любого города или населённого пункта в мире онлайн..."
    },
    "Switch Temperature Units (°C / °F)": {
        "zh_CN": "切换温度单位 (°C / °F)",
        "it": "Cambia unità di temperatura (°C / °F)",
        "es": "Cambiar unidades de temperatura (°C / °F)",
        "fr": "Changer d'unité de température (°C / °F)",
        "ca": "Canvia les unitats de temperatura (°C / °F)",
        "de": "Temperatureinheit wechseln (°C / °F)",
        "uk": "Перемкнути одиниці температури (°C / °F)",
        "ru": "Переключить единицы температуры (°C / °F)"
    },
    "Weather Map": {
        "zh_CN": "天气地图",
        "it": "Mappa Meteo",
        "es": "Mapa Meteorológico",
        "fr": "Carte Météo",
        "ca": "Mapa Meteorològic",
        "de": "Wetterkarte",
        "uk": "Карта погоди",
        "ru": "Карта погоды"
    },
    "Wind": {
        "zh_CN": "风场",
        "it": "Vento",
        "es": "Viento",
        "fr": "Vent",
        "ca": "Vent",
        "de": "Wind",
        "uk": "Вітер",
        "ru": "Ветер"
    },
    "Wind Vectors": {
        "zh_CN": "风向矢量",
        "it": "Vettori del Vento",
        "es": "Vectores de Viento",
        "fr": "Vecteurs de vent",
        "ca": "Vectors de Vent",
        "de": "Windvektoren",
        "uk": "Вектори вітру",
        "ru": "Векторы ветра"
    },
    "🌍 Weather Map...": {
        "zh_CN": "🌍 天气地图...",
        "it": "🌍 Mappa Meteo...",
        "es": "🌍 Mapa Meteo...",
        "fr": "🌍 Carte Météo...",
        "ca": "🌍 Mapa Meteo...",
        "de": "🌍 Wetterkarte...",
        "uk": "🌍 Карта погоди...",
        "ru": "🌍 Карта погоды..."
    },
    "Relief": {
        "zh_CN": "地形",
        "it": "Rilievo",
        "es": "Relieve",
        "fr": "Relief",
        "ca": "Relleu",
        "de": "Relief",
        "uk": "Рельєф",
        "ru": "Рельеф"
    },
    "Physical Elevation & 3D Hillshade": {
        "zh_CN": "物理海拔与 3D 山体阴影",
        "it": "Altimetria Fisica e Ombreggiatura 3D",
        "es": "Elevación Física y Relieve 3D",
        "fr": "Relief physique et ombrage 3D",
        "ca": "Elevació Física i Ombrejat 3D",
        "de": "Physische Höhe & 3D-Schummerung",
        "uk": "Фізичний рельєф та 3D-тіні",
        "ru": "Физический рельеф и 3D-тени"
    },
    "Highways & Major Roads": {
        "zh_CN": "高速公路与主要干道",
        "it": "Autostrade e Strade Principali",
        "es": "Autopistas y Carreteras Principales",
        "fr": "Autoroutes et routes principales",
        "ca": "Autopistes i Carreteres Principals",
        "de": "Autobahnen & Hauptstraßen",
        "uk": "Автомагістралі та головні дороги",
        "ru": "Автомагистрали и главные дороги"
    },
    "Timezones & Day/Night": {
        "zh_CN": "时区与昼夜分界",
        "it": "Fusi Orari e Giorno/Notte",
        "es": "Zonas Horarias y Día/Noche",
        "fr": "Fuseaux horaires et Jour/Nuit",
        "ca": "Fusos Horaris i Dia/Nit",
        "de": "Zeitzonen & Tag/Nacht",
        "uk": "Часові пояси та День/Ніч",
        "ru": "Часовые пояса и День/Ночь"
    },
    "Temp": {
        "zh_CN": "气温",
        "it": "Temp",
        "es": "Temp",
        "fr": "Temp",
        "ca": "Temp",
        "de": "Temp",
        "uk": "Темп",
        "ru": "Темп"
    },
    "Temperature Heatmap & Values": {
        "zh_CN": "气温热力图与数值",
        "it": "Mappa Termica e Valori Temperatura",
        "es": "Mapa Térmico y Valores de Temperatura",
        "fr": "Carte thermique et températures",
        "ca": "Mapa Tèrmic i Valors de Temperatura",
        "de": "Temperatur-Heatmap & Werte",
        "uk": "Теплова карта температур і значення",
        "ru": "Тепловая карта температур и значения"
    },
    "Live": {
        "zh_CN": "实时",
        "it": "Live",
        "es": "En vivo",
        "fr": "Direct",
        "ca": "En directe",
        "de": "Live",
        "uk": "Наживо",
        "ru": "Прямой эфир"
    },
    "Satellite": {
        "zh_CN": "卫星",
        "it": "Satellite",
        "es": "Satélite",
        "fr": "Satellite",
        "ca": "Satèl·lit",
        "de": "Satellit",
        "uk": "Супутник",
        "ru": "Спутник"
    },
    "Forecast": {
        "zh_CN": "预报",
        "it": "Previsione",
        "es": "Pronóstico",
        "fr": "Prévision",
        "ca": "Previsió",
        "de": "Vorhersage",
        "uk": "Прогноз",
        "ru": "Прогноз"
    },
    "Play / Pause 12-hour weather timeline (-6h Satellite to +6h Forecast)": {
        "zh_CN": "播放/暂停 12 小时天气时间轴（-6小时卫星至 +6小时预报）",
        "it": "Riproduci / Pausa timeline meteo 12 ore (-6h Satellite fino a +6h Previsione)",
        "es": "Reproducir / Pausar línea de tiempo de 12 horas (-6h Satélite a +6h Pronóstico)",
        "fr": "Lire / Mettre en pause la chronologie météo de 12 h (-6h Satellite à +6h Prévision)",
        "ca": "Reprodueix / Pausa la línia temporal meteo de 12 h (-6h Satèl·lit a +6h Previsió)",
        "de": "12-Stunden-Wetterzeitachse wiedergeben / pausieren (-6h Satellit bis +6h Vorhersage)",
        "uk": "Відтворити / Призупинити 12-годинну шкалу погоди (-6 год Супутник до +6 год Прогноз)",
        "ru": "Воспроизвести / Пауза 12-часовой шкалы погоды (-6 ч Спутник до +6 ч Прогноз)"
    },
    "Jump back to Live weather": {
        "zh_CN": "返回实时天气",
        "it": "Torna al meteo Live",
        "es": "Volver al clima en vivo",
        "fr": "Revenir à la météo en direct",
        "ca": "Torna a la meteorologia en directe",
        "de": "Zurück zum Live-Wetter",
        "uk": "Повернутися до поточної погоди",
        "ru": "Вернуться к текущей погоде"
    },
    "Rain Intensity": {
        "zh_CN": "降雨强度",
        "it": "Intensità pioggia",
        "es": "Intensidad de lluvia",
        "fr": "Intensité de pluie",
        "ca": "Intensitat de pluja",
        "de": "Regenintensität",
        "uk": "Інтенсивність дощу",
        "ru": "Интенсивность дождя"
    },
    "Temperature": {
        "zh_CN": "温度",
        "it": "Temperatura",
        "es": "Temperatura",
        "fr": "Température",
        "ca": "Temperatura",
        "de": "Temperatur",
        "uk": "Температура",
        "ru": "Температура"
    },
    "Elevation": {
        "zh_CN": "海拔",
        "it": "Altitudine",
        "es": "Altitud",
        "fr": "Altitude",
        "ca": "Altitud",
        "de": "Höhe",
        "uk": "Висота",
        "ru": "Высота"
    },
    "High": {
        "zh_CN": "高压",
        "it": "Alta",
        "es": "Alta",
        "fr": "Haute",
        "ca": "Alta",
        "de": "Hoch",
        "uk": "Високий",
        "ru": "Высокое"
    },
    "Low": {
        "zh_CN": "低压",
        "it": "Bassa",
        "es": "Baja",
        "fr": "Basse",
        "ca": "Baixa",
        "de": "Tief",
        "uk": "Низький",
        "ru": "Низкое"
    },
    "🌍 City Chooser / Weather Map": {
        "zh_CN": "🌍 选择城市 / 天气地图",
        "it": "🌍 Scegli Città / Mappa Meteo",
        "es": "🌍 Elegir Ciudad / Mapa del Tiempo",
        "fr": "🌍 Choisir Ville / Carte Météo",
        "ca": "🌍 Tria Ciutat / Mapa del Temps",
        "de": "🌍 Stadt wählen / Wetterkarte",
        "uk": "🌍 Вибір міста / Карта погоди",
        "ru": "🌍 Выбор города / Карта погоды"
    },
    "📍 Pick on Map": {
        "zh_CN": "📍 在地图上选择",
        "it": "📍 Scegli su Mappa",
        "es": "📍 Elegir en el Mapa",
        "fr": "📍 Choisir sur Carte",
        "ca": "📍 Tria al Mapa",
        "de": "📍 Auf Karte wählen",
        "uk": "📍 Обрати на карті",
        "ru": "📍 Выбрать на карте"
    },
    "Click the map to choose your weather city": {
        "zh_CN": "点击地图以选择天气城市",
        "it": "Clicca sulla mappa per scegliere la città meteo",
        "es": "Haz clic en el mapa para elegir tu ciudad meteorológica",
        "fr": "Cliquez sur la carte pour choisir votre ville météo",
        "ca": "Fes clic al mapa per triar la ciutat meteorològica",
        "de": "Klicken Sie auf die Karte, um Ihre Wetterstadt zu wählen",
        "uk": "Натисніть на карту, щоб обрати місто для погоди",
        "ru": "Нажмите на карту, чтобы выбрать город для погоды"
    },
    "Drag to pan • Scroll/Pinch to zoom • Click 📍 Pick on Map or search to change city": {
        "zh_CN": "拖动平移 • 滚轮/双指缩放 • 点击 📍 在地图上选择 或搜索以更改城市",
        "it": "Trascina per spostare • Rotella/Pinch per zoom • Clicca 📍 Scegli su Mappa o cerca per cambiare città",
        "es": "Arrastra para mover • Rueda/Pellizco para zoom • Pulsa 📍 Elegir en el Mapa o busca para cambiar ciudad",
        "fr": "Glisser pour déplacer • Molette/Pincement pour zoomer • Cliquez sur 📍 Choisir sur Carte ou recherchez",
        "ca": "Arrossega per moure • Roda/Pessic per zoom • Clica 📍 Tria al Mapa o cerca per canviar ciutat",
        "de": "Ziehen zum Verschieben • Scrollen/Pinch zum Zoomen • Klick auf 📍 Auf Karte wählen oder suchen",
        "uk": "Перетягніть для переміщення • Колесо/щипок для масштабу • Натисніть 📍 Обрати на карті або пошук",
        "ru": "Перетащите для перемещения • Колесо/щипок для масштаба • Нажмите 📍 Выбрать на карте или поиск"
    }
}

languages = [
    {
        "code": "zh_CN",
        "name": "Chinese (Simplified)",
        "locale": "zh_CN.UTF-8",
        "team": "Chinese (Simplified) <zh_CN@li.org>",
        "plural": "nplurals=1; plural=0;\n",
        "author": "史有虎 (IFtiger-hu) <2212363803@qq.com>"
    },
    {
        "code": "it",
        "name": "Italian",
        "locale": "it_IT.UTF-8",
        "team": "Italian <it@li.org>",
        "plural": "nplurals=2; plural=(n != 1);\n",
        "author": "Sergio Melas <sergiomelas@gmail.com>"
    },
    {
        "code": "es",
        "name": "Spanish",
        "locale": "es_ES.UTF-8",
        "team": "Spanish <es@li.org>",
        "plural": "nplurals=2; plural=(n != 1);\n",
        "author": "Sergio Melas <sergiomelas@gmail.com>"
    },
    {
        "code": "fr",
        "name": "French",
        "locale": "fr_FR.UTF-8",
        "team": "French <fr@li.org>",
        "plural": "nplurals=2; plural=(n > 1);\n",
        "author": "Sergio Melas <sergiomelas@gmail.com>"
    },
    {
        "code": "ca",
        "name": "Catalan",
        "locale": "ca_ES.UTF-8",
        "team": "Catalan <ca@li.org>",
        "plural": "nplurals=2; plural=(n != 1);\n",
        "author": "Sergio Melas <sergiomelas@gmail.com>"
    },
    {
        "code": "de",
        "name": "German",
        "locale": "de_DE.UTF-8",
        "team": "German <de@li.org>",
        "plural": "nplurals=2; plural=(n != 1);\n",
        "author": "Renate Schwiedernoch <renate.schwiedernoch@gmail.com>"
    },
    {
        "code": "uk",
        "name": "Ukrainian",
        "locale": "uk_UA.UTF-8",
        "team": "Ukrainian <uk@li.org>",
        "plural": "nplurals=3; plural=(n%10==1 && n%100!=11 ? 0 : n%10>=2 && n%10<=4 && (n%100<10 || n%100>=20) ? 1 : 2);\\n",
        "author": "Michailo Buchko <mixabuchko@gmail.com>"
    },
    {
        "code": "ru",
        "name": "Russian",
        "locale": "ru_RU.UTF-8",
        "team": "Russian <ru@li.org>",
        "plural": "nplurals=3; plural=(n%10==1 && n%100!=11 ? 0 : n%10>=2 && n%10<=4 && (n%100<10 || n%100>=20) ? 1 : 2);\n",
        "author": "sfs <sfslinux@gmail.com>"
    }
]

norm_dict = {}
for k, v in translations.items():
    norm_dict[k] = v
    if "\\n" in k:
        norm_dict[k.replace("\\n", "\n")] = v
    if "\n" in k:
        norm_dict[k.replace("\n", "\\n")] = v

def format_po_string(s):
    escaped = s.replace('"', '\\"')
    if "\n" in escaped:
        lines = escaped.split("\n")
        res = 'msgstr ""\n'
        for i, l in enumerate(lines):
            if i < len(lines) - 1:
                res += f'"{l}\\n"\n'
            else:
                res += f'"{l}"'
        return res
    else:
        return f'msgstr "{escaped}"'

import glob

script_dir = os.path.dirname(os.path.abspath(__file__))
candidate_root = os.path.dirname(script_dir)
if os.path.exists(os.path.join(candidate_root, "data", "ui", "preferences.ui")):
    repo_root = candidate_root
else:
    repo_root = script_dir
os.chdir(repo_root)
os.makedirs("po", exist_ok=True)

import configparser
version_file = os.path.join(repo_root, "VERSION")
pkg_version = "0.7.1"
copyright_holder = "Sergio Melas"
copyright_email = "sergiomelas@gmail.com"
if os.path.exists(version_file):
    _cfg = configparser.ConfigParser(interpolation=None)
    _cfg.read(version_file, encoding="utf-8")
    if _cfg.has_section("Release"):
        pkg_version = _cfg.get("Release", "Version", fallback=pkg_version).strip()
        copyright_holder = _cfg.get("Release", "CopyrightHolder", fallback=copyright_holder).strip()
        copyright_email = _cfg.get("Release", "CopyrightEmail", fallback=copyright_email).strip()

vala_files = sorted(glob.glob("hal/**/*.vala", recursive=True) + glob.glob("lib/**/*.vala", recursive=True) + glob.glob("src/**/*.vala", recursive=True))
ui_files = ["data/ui/preferences.ui"] if os.path.exists("data/ui/preferences.ui") else []
if vala_files and ui_files:
    subprocess.run([
        "xgettext",
        "--package-name=wayplank",
        f"--package-version={pkg_version}",
        f"--msgid-bugs-address={copyright_email}",
        f"--copyright-holder={copyright_holder} <{copyright_email}>",
        "--from-code=UTF-8",
        "-k_", "-kN_",
        "-o", "po/wayplank.pot"
    ] + vala_files + ui_files, check=True)
else:
    with open("po/wayplank.pot", "w", encoding="utf-8") as f:
        f.write(f'msgid ""\nmsgstr ""\n"Project-Id-Version: wayplank {pkg_version}\\n"\n"MIME-Version: 1.0\\n"\n"Content-Type: text/plain; charset=UTF-8\\n"\n"Content-Transfer-Encoding: 8bit\\n"\n\n')
        for k in sorted(translations.keys()):
            id_str = format_po_string(k).replace("msgstr ", "msgid ", 1)
            f.write(f"#: standalone:1\n{id_str}\nmsgstr \"\"\n\n")

for lang_info in languages:
    code = lang_info["code"]
    po_path = f"po/{code}.po"
    subprocess.run(["rm", "-f", po_path], check=False)
    subprocess.run([
        "msginit", "--input=po/wayplank.pot", f"--output={po_path}",
        f"--locale={lang_info['locale']}", "--no-translator"
    ], check=True, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)

    with open(po_path, "r", encoding="utf-8") as f:
        content = f.read()

    blocks = re.split(r'\n\n(?=#: )', content)
    header = blocks[0]
    header = re.sub(r'"Project-Id-Version: [^\\]*\\n"', f'"Project-Id-Version: wayplank {pkg_version}\\\\n"', header)
    header = re.sub(r'"Last-Translator: [^\\]*\\n"', f'"Last-Translator: {lang_info["author"]}\\\\n"', header)
    header = re.sub(r'"Language-Team: [^\\]*\\n"', f'"Language-Team: {lang_info["team"]}\\\\n"', header)
    new_blocks = [header]
    mapped = 0

    for b in blocks[1:]:
        m = re.search(r'msgid ((\"[^\n]*\"\n)+)msgstr ((\"[^\n]*\"\n?)+)', b)
        if m:
            lines = m.group(1).strip().splitlines()
            val = ''.join([line[1:-1] for line in lines])
            val = val.replace('\\"', '"').replace('\\n', '\n')

            if val in norm_dict and code in norm_dict[val]:
                t = norm_dict[val][code]
                new_msgstr = format_po_string(t)
                idx = b.find("msgstr")
                b_updated = b[:idx] + new_msgstr + "\n"
                new_blocks.append(b_updated.strip())
                mapped += 1
            else:
                new_blocks.append(b.strip())
        else:
            new_blocks.append(b.strip())

    with open(po_path, "w", encoding="utf-8") as f:
        f.write("\n\n".join(new_blocks) + "\n")

    res = subprocess.run(["msgfmt", "-c", "-v", po_path, "-o", "/dev/null"], capture_output=True, text=True)
    print(f"[{code}] {lang_info['name']}: {mapped} translated messages. ({res.stderr.strip()})")
