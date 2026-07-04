# Edge Auto Search

Tool nay mo Microsoft Edge bang profile dang dang nhap tren may, doc tung dong trong
`queries.txt`, tu dong nhap vao thanh dia chi/tim kiem, bam Enter, roi lap lai
voi tu khoa tiep theo.

## Cach dung

1. Sua `queries.txt`, moi dong la mot tu khoa.
2. Mo PowerShell tai thu muc nay.
3. Chay:

```powershell
.\edge-auto-search.ps1
```

Mac dinh tool tu dong go vao Edge, delay moi ky tu random 120-200ms, va cho
random 3-6 giay giua moi lan search.

## Tuy chon

Dung Google khi mo truc tiep bang URL:

```powershell
.\edge-auto-search.ps1 -OpenDirectUrl -SearchEngine Google
```

Doi khoang thoi gian cho giua moi lan search:

```powershell
.\edge-auto-search.ps1 -MinDelaySeconds 5 -MaxDelaySeconds 10
```

Chinh khoang toc do nhap tung ky tu:

```powershell
.\edge-auto-search.ps1 -MinTypingDelayMilliseconds 200 -MaxTypingDelayMilliseconds 350
```

So cang lon thi go cang cham. Mac dinh random 120-200 mili giay moi ky tu.

Dan ca tu khoa ngay lap tuc, nhanh hon nhap tung ky tu:

```powershell
.\edge-auto-search.ps1 -PasteInstantly
```

Mo truc tiep URL search, khong go vao thanh dia chi:

```powershell
.\edge-auto-search.ps1 -OpenDirectUrl
```

Neu Windows chan script, chay lenh nay mot lan trong PowerShell:

```powershell
Set-ExecutionPolicy -Scope CurrentUser RemoteSigned
```
