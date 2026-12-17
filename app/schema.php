<?php
declare(strict_types=1);
/* Danh sách trường có thể quản trị. Không nhận tên bảng/cột tùy ý từ client. */
function admin_schema(): array
{
    return [
        'locations' => [
            'code'=>['text',50,true], 'name'=>['text',180,true], 'floor'=>['text',100,false],
            'description'=>['text',10000,false], 'coord_x'=>['number',1200,false], 'coord_y'=>['number',800,false], 'image_url'=>['image',1000,false],
        ],
        'departments' => [
            'location_id'=>['id',0,false], 'name'=>['text',180,true], 'short_name'=>['text',80,false],
            'functions'=>['text',10000,false], 'working_hours'=>['text',255,false], 'contact_info'=>['text',10000,false], 'image_url'=>['image',1000,false],
        ],
        'department_images' => ['department_id'=>['id',0,true], 'image_url'=>['image',1000,true], 'caption'=>['text',255,false]],
        'procedures' => ['title'=>['text',180,true], 'description'=>['text',10000,false], 'order_index'=>['integer',100000,true], 'image_url'=>['image',1000,false]],
        'procedure_images' => ['procedure_id'=>['id',0,true], 'image_url'=>['image',1000,true], 'caption'=>['text',255,false]],
        'procedure_steps' => [
            'procedure_id'=>['id',0,true], 'department_id'=>['id',0,false], 'step_number'=>['positive',100000,true],
            'title'=>['text',200,true], 'instructions'=>['text',10000,false], 'required_documents'=>['documents',0,true],
            'note'=>['text',10000,false], 'image_url'=>['image',1000,false],
        ],
        'dormitories' => [
            'area_name'=>['text',180,true], 'room_type'=>['text',180,false], 'price_per_month'=>['number',999999999999,false],
            'capacity'=>['positive',100000,false], 'amenities'=>['text',10000,false], 'registration_guide'=>['text',10000,false],
            'location_id'=>['id',0,false], 'image_url'=>['image',1000,false],
        ],
        'academic_terms' => ['term'=>['text',180,true], 'category'=>['text',120,false], 'definition'=>['text',10000,true], 'example'=>['text',10000,false]],
    ];
}

function positive_id($value, string $label = 'Mã bản ghi'): int
{
    if ((!is_int($value) && !is_string($value)) || !preg_match('/^[1-9][0-9]{0,17}$/', (string) $value)) {
        respond(null, $label . ' không hợp lệ.', 422, 'invalid_id');
    }
    $id = (int) $value;
    if ($id <= 0) respond(null, $label . ' không hợp lệ.', 422, 'invalid_id');
    return $id;
}

function validate_record(string $table, array $payload): array
{
    $schemas = admin_schema();
    if (!isset($schemas[$table])) respond(null, 'Bảng không hợp lệ.', 400, 'invalid_table');
    $schema = $schemas[$table];
    foreach ($payload as $key => $_value) {
        if (!is_string($key) || !array_key_exists($key, $schema)) respond(null, 'Trường dữ liệu không được phép.', 400, 'invalid_field');
    }
    $result = [];
    foreach ($schema as $key => [$type, $max, $required]) {
        $value = $payload[$key] ?? null;
        if ($type === 'documents') {
            if (!is_array($value) || array_values($value) !== $value || count($value) > 100) respond(null, 'Danh sách giấy tờ không hợp lệ.', 422, 'invalid_documents');
            $docs = [];
            foreach ($value as $item) {
                $item = text_value($item, 'giấy tờ', 255, true);
                if (in_array($item, $docs, true)) respond(null, 'Giấy tờ trong một bước không được trùng tên.', 422, 'duplicate_documents');
                $docs[] = $item;
            }
            $result[$key] = json_encode($docs, JSON_UNESCAPED_UNICODE | JSON_THROW_ON_ERROR);
            continue;
        }
        if ($type === 'text' || $type === 'image') {
            $text = text_value($value, $key, $max, $required);
            if ($type === 'image' && $text !== null) {
                $relative = (bool) preg_match('~^uploads/[a-f0-9]{40}\.(jpg|png|webp|gif)$~', $text);
                $url = filter_var($text, FILTER_VALIDATE_URL);
                $scheme = strtolower((string) parse_url($text, PHP_URL_SCHEME));
                if (!$relative && (!$url || !in_array($scheme, ['http','https'], true))) respond(null, 'URL ảnh phải là đường dẫn ảnh đã tải lên hoặc URL http/https.', 422, 'invalid_image');
            }
            $result[$key] = $text;
            continue;
        }
        if ($value === null || $value === '') {
            if ($required) respond(null, 'Thiếu trường ' . $key . '.', 422, 'invalid_input');
            $result[$key] = null;
            continue;
        }
        if ($type === 'id') { $result[$key] = positive_id($value, $key); continue; }
        if ((!is_string($value) && !is_int($value) && !is_float($value)) || !is_numeric($value)) respond(null, $key . ' phải là số.', 422, 'invalid_input');
        $number = (float) $value;
        if (!is_finite($number) || $number < 0 || ($max > 0 && $number > $max)) respond(null, $key . ' nằm ngoài phạm vi cho phép.', 422, 'invalid_input');
        if (($type === 'integer' || $type === 'positive') && floor($number) !== $number) respond(null, $key . ' phải là số nguyên.', 422, 'invalid_input');
        if ($type === 'positive' && $number < 1) respond(null, $key . ' phải lớn hơn 0.', 422, 'invalid_input');
        $result[$key] = ($type === 'integer' || $type === 'positive') ? (int) $number : $number;
    }
    return $result;
}
