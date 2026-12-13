# 전공물리 기출 아카이브 PWA

## GitHub Pages 무료 배포
1. https://github.com/new 에서 공개(Public) 저장소를 생성합니다. 예: physics-bank
2. ZIP을 풀고 index.html, sw.js, manifest.webmanifest, icons 폴더, .nojekyll을 저장소 최상위에 업로드하고 Commit changes를 누릅니다.
3. Settings → Pages → Build and deployment → Deploy from a branch → main / (root) → Save.
4. Pages에 표시되는 HTTPS 주소로 접속합니다. 예: https://계정명.github.io/physics-bank/ (예시이며 실제 주소 아님).
5. iOS Safari 공유 → 홈 화면에 추가. PC Chrome/Edge는 설치 메뉴 사용.

## 데이터 및 제한
- 기존 92개 색인 유지. 실제 기출 원문은 직접 등록.
- 기본 검색과 시험지 편집은 최초 온라인 접속 후 오프라인 사용 가능하도록 구성. PDF 추출은 외부 PDF.js CDN을 사용하므로 인터넷 필요.
- 데이터는 기기 및 브라우저별 IndexedDB에 저장. 자동 동기화 없음. 기존 HTML 또는 다른 기기의 JSON 백업을 가져오기. 공개 저장소에 개인 백업이나 시험 원문을 올리지 마세요.
- iOS 저장소 삭제 가능성에 대비해 JSON 백업을 보관하세요. PDF 출력은 브라우저 인쇄 기능을 이용합니다.
- 실제 기기 및 호스팅 환경에서 설치·PDF 출력·오프라인 기능 확인 필요.


### v3.1
검색, PDF 등록, 문항 편집의 시험 구분에서 1차 및 2차 1·2교시 선택지를 제거했습니다. 기존 저장 데이터는 삭제하지 않습니다.
