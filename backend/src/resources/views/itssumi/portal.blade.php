<!doctype html>
<html lang="id">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<meta name="csrf-token" content="{{ csrf_token() }}">
<title>ItsSumi · Teman tumbuh si kecil</title>
<link rel="icon" href="{{ asset('its21/mascot.png') }}">
<link rel="stylesheet" href="{{ asset('its21/portal.css') }}">
</head>
<body data-root="{{ route('itsweb.home', [], false) }}" data-signed="{{ $signed ? '1' : '0' }}" data-logo="{{ asset('its21/mascot.png') }}">
<div id="app"></div>
<dialog id="modal"></dialog><div id="toast" role="status"></div>
<noscript>Aktifkan JavaScript untuk membuka ItsSumi.</noscript>
<script src="{{ asset('its21/portal.js') }}" defer></script>
</body></html>
