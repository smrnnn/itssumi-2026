<?php

namespace App\Http\Controllers;

use Illuminate\Http\Client\ConnectionException;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Http;

class ItsSumiWebController extends Controller
{
    private const KEY = 'itsweb_token';
    private const API = 'http://fastapi:8000/api/v1/';

    public function home()
    {
        return response()->view('itssumi.portal', ['signed' => session()->has(self::KEY)])
            ->header('Cache-Control', 'private, no-store')
            ->header('X-Frame-Options', 'SAMEORIGIN')
            ->header('Referrer-Policy', 'same-origin');
    }

    private function client()
    {
        $http = Http::baseUrl(self::API)->acceptJson()->connectTimeout(4)->timeout(18)->withoutRedirecting();
        return session()->has(self::KEY) ? $http->withToken(session(self::KEY)) : $http;
    }

    private function reply($data, int $status = 200)
    {
        return response()->json($data, $status, ['Cache-Control' => 'private, no-store']);
    }

    private function clearToken(Request $request): void
    {
        $request->session()->forget(self::KEY);
        $request->session()->regenerate(true);
    }

    public function data(Request $request, string $action)
    {
        $auth = in_array($action, ['login','register'], true);
        if (!$auth && !session()->has(self::KEY)) {
            return $this->reply(['detail'=>'Sesi berakhir. Silakan masuk lagi.'], 401);
        }
        if ($auth && session()->has(self::KEY)) {
            return $this->reply(['detail'=>'Sesi sudah berubah. Muat ulang halaman.'], 409);
        }
        $child = max(0, $request->integer('child'));
        $id = max(0, $request->integer('id'));
        $c = "children/$child";
        $measure = ['tanggal_pengukuran','berat_badan','tinggi_badan','posisi_pengukuran',
            'kondisi_anak','catatan_bunda','tempat_pengukuran'];
        $fields = ['nama','tanggal_lahir','jenis_kelamin'];
        $spec = match ($action) {
            'register' => ['POST','auth/register',['name','email','password','password_confirmation']],
            'login' => ['POST','auth/login',['email','password']],
            'logout' => ['POST','auth/logout',[]],
            'me' => ['GET','auth/me',[]],
            'profile' => ['PATCH','profile',['name']],
            'password' => ['PUT','profile/password',['current_password','new_password','new_password_confirmation']],
            'children' => ['GET','children',[]],
            'create' => ['POST','children',$fields],
            'edit' => ['PATCH',$c,$fields],
            'allergens' => ['GET','allergens',[]],
            'allergies' => ['GET',"$c/allergies",[]],
            'saveallergies' => ['PUT',"$c/allergies",['alergen_ids']],
            'growth' => ['GET',"$c/growth",['limit','offset']],
            'measure' => ['POST',"$c/growth",$measure],
            'correct' => ['PATCH',"$c/growth/$id",$measure],
            'assessment' => ['GET',"$c/nutrition/assessment/$id",[]],
            'akg' => ['GET',"$c/nutrition/akg",[]],
            'recommend' => ['POST',"$c/nutrition/recommendations",[
                'allergy_confirmed','clinical_concern','other_known_allergy','feeding_ready','alergen_ids']],
            'menus' => ['GET','menus',['jenis_menu','limit','offset']],
            'detail' => ['GET',"menus/$id",[]],
            default => null,
        };
        if (!$spec) {
            return $this->reply(['detail'=>'Permintaan tidak dikenali.'], 404);
        }
        [$method, $path, $keys] = $spec;
        $body = $request->only($keys);
        if ($action === 'password') {
            $body['new_password'] = $request->input('password');
            $body['new_password_confirmation'] = $request->input('password_confirmation');
        }
        try {
            $response = $this->client()->send($method, $path,
                $keys ? [($method === 'GET' ? 'query' : 'json') => $body] : []);
        } catch (ConnectionException $e) {
            if ($action === 'logout') {
                $this->clearToken($request);
                return $this->reply(['notice'=>'Sesi lokal ditutup. Pencabutan di server belum terkonfirmasi.']);
            }
            return $this->reply(['detail'=>'Server tidak merespons. Periksa data sebelum menyimpan ulang.'], 503);
        }
        if ($action === 'logout') {
            $this->clearToken($request);
            return $this->reply(['notice'=>$response->successful() ? 'Berhasil keluar.' :
                'Sesi lokal ditutup. Pencabutan di server belum terkonfirmasi.']);
        }
        if (!$response->successful()) {
            $status = $response->status();
            if ($status === 401 && !$auth) {
                $this->clearToken($request);
            }
            $message = match ($status) {
                401 => $auth ? 'Email atau kata sandi salah.' : 'Sesi berakhir. Silakan masuk kembali.',
                403 => 'Akses ditolak.',
                404 => 'Data tidak ditemukan atau sudah tidak tersedia.',
                409 => $auth ? 'Email sudah terdaftar.' : 'Data sudah berubah. Muat ulang halaman.',
                400, 422 => is_string($response->json('detail')) ? $response->json('detail') : 'Periksa data yang dimasukkan.',
                429 => 'Terlalu banyak percobaan. Tunggu sebentar.',
                default => 'Layanan sementara tidak tersedia.',
            };
            return $this->reply(['detail'=>$message], $status >= 400 ? $status : 502);
        }
        if ($auth) {
            $token = $response->json('access_token');
            if (!is_string($token) || $token === '') {
                return $this->reply(['detail'=>'Sesi belum tersedia.'], 502);
            }
            $request->session()->regenerate(true);
            $request->session()->put(self::KEY, $token);
            return $this->reply(['ok'=>true]);
        }
        if ($action === 'password') {
            $this->clearToken($request);
            return $this->reply(['ok'=>true]);
        }
        return $this->reply($response->json());
    }

    public function photo(int $id)
    {
        abort_unless(session()->has(self::KEY), 401);
        try {
            $photo = $this->client()->get("menus/$id/photo");
        } catch (ConnectionException $e) {
            abort(503);
        }
        $mime = $photo->header('Content-Type');
        abort_unless($photo->ok() && in_array($mime, ['image/jpeg','image/png','image/webp'], true), 404);
        return response($photo->body(), 200, ['Content-Type'=>$mime,
            'Cache-Control'=>'private, no-store','X-Content-Type-Options'=>'nosniff']);
    }
}
