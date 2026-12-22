# API catbox.moe

Endpoint: `POST https://catbox.moe/user/api.php` (multipart/form-data).
Balasan berupa teks biasa. Upload sukses = URL `https://...`.

## fileupload

Field: `reqtype=fileupload`, `fileToUpload=<file>`, `userhash` (opsional).

## urlupload

Field: `reqtype=urlupload`, `url=<http(s) URL>`, `userhash` (opsional).

## deletefiles

Field: `reqtype=deletefiles`, `userhash` (wajib), `files=<nama1> <nama2>`.

## createalbum

Field: `reqtype=createalbum`, `userhash` (wajib), `title`, `desc`,
`files=<nama1> <nama2>` (dipisah spasi).

## Catatan Meong

- `userhash` tidak pernah di-log; logging interceptor meredaksinya.
- Semua panggilan lewat `core/network/catbox_client.dart`.
- Nama file untuk delete/createalbum diambil dari URL
  `https://files.catbox.moe/<nama>`.
- Batas ukuran file: 200 MB.
