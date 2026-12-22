<?php
$doiTuong = $taoNhom ? 'nhóm câu hỏi' : 'câu hỏi';
$tieuDeTrang = ($nhom ? 'Chi tiết ' : 'Tạo ') . $doiTuong . ' · ' . $phan['skill_name'] . ' · Part ' . $phan['part_number'];
$cacBo = $truong['lua_chon'] ? [] : danhSachBoTieuChi();
$soDong = max(count($cacCau), $taoNhom ? ($soCauNhom ?: 2) : 1);
require $thuMucGiaoDien . '/header.php';
?>
<div class="actions">
    <a href="?trang=<?= hienThi($kho) ?>">← Ngân hàng câu hỏi</a>
    <?php if (!empty($cacCau[0]['id'])) { ?>
        <a class="nut cancel" href="?trang=<?= hienThi($kho) ?>&amp;che_do=xem-truoc&amp;id=<?= $cacCau[0]['id'] ?>">Xem trước như thí sinh</a>
    <?php } ?>
</div>
<form method="post" enctype="multipart/form-data" class="editor wide" id="question-editor">
    <?php maBaoVe(); ?>
    <?php if ($doiNguLieu || $choSaoChep) { ?>
        <fieldset>
            <legend><?= $taoNhom ? 'Ngữ liệu chung' : 'Ngữ liệu câu hỏi' ?></legend>
            <?php if ($nhom) { hienNguLieu($nhom); } ?>
            <?php if (!$doiNguLieu) { ?><p>Thay đổi ngữ liệu tại đây áp dụng khi lưu thành bản mới.</p><?php } ?>
            <?php if ($truong['am_thanh'] || !empty($nhom['audio_url'])) { ?>
                <label>Tải âm thanh<?= $truong['am_thanh'] ? ' (bắt buộc)' : '' ?>
                    <input type="file" name="am_thanh" accept=".mp3,.wav,.ogg" <?= $truong['am_thanh'] && empty($nhom['audio_url']) ? 'required' : '' ?>>
                </label>
            <?php } ?>
            <?php if ($truong['hinh_anh'] || $truong['doan_van'] || !empty($nhom['image_url'])) { ?>
                <label>Tải hình ảnh<?= $truong['hinh_anh'] ? ' (bắt buộc)' : '' ?>
                    <input type="file" name="hinh_anh" accept=".jpg,.jpeg,.png,.webp" <?= $truong['hinh_anh'] && empty($nhom['image_url']) ? 'required' : '' ?>>
                </label>
            <?php } ?>
            <?php if ($truong['doan_van'] || !empty($nhom['passage_text'])) { ?>
                <label>Đoạn văn hoặc dữ liệu cho sẵn<textarea name="doan_van"><?= hienThi($nhom['passage_text'] ?? '') ?></textarea></label>
            <?php } ?>
            <details<?= !empty($nhom['instruction']) ? ' open' : '' ?>>
                <summary>Hướng dẫn bổ sung</summary>
                <label>Hướng dẫn<input name="huong_dan" value="<?= hienThi($nhom['instruction'] ?? '') ?>"></label>
            </details>
            <?php if ($truong['am_thanh'] || $truong['hinh_anh'] || $truong['doan_van'] || !empty($nhom['audio_url']) || !empty($nhom['image_url'])) { ?>
                <small>Tối đa 2 MB mỗi tệp.<?= $nhom ? ' Để trống ô tải tệp để giữ tệp hiện tại.' : '' ?></small>
            <?php } ?>
        </fieldset>
    <?php } elseif ($nhom) { ?>
        <fieldset><legend><?= $soCauNhom !== null ? 'Ngữ liệu chung · chỉ xem' : 'Ngữ liệu' ?></legend>
            <?php hienNguLieu($nhom); ?>
        </fieldset>
    <?php } ?>
    <?php if (!$choLuu) { ?><p><?= $coQuyen ? 'Nội dung đã dùng trong đề.' : 'Bạn đang xem nội dung do giảng viên khác tạo.' ?></p><?php } ?>
    <div id="question-fields">
        <?php
        for ($i = 0; $i < $soDong; $i++) {
            $dong = $cacCau[$i] ?? [];
            require __DIR__ . '/mot-cau.php';
        }
        ?>
    </div>
    <?php if ($taoNhom && $soCauNhom === 0 && ($choLuu || $choSaoChep)) { ?>
        <button type="button" class="cancel" id="add-question">+ Thêm vùng câu hỏi</button>
        <template id="question-template">
            <?php $i = '__index__'; $dong = []; require __DIR__ . '/mot-cau.php'; ?>
        </template>
    <?php } ?>
    <?php if (!$truong['lua_chon'] && ($choLuu || $choSaoChep || ($cauDaDung && $coQuyen))) { ?>
        <div class="actions">
            <a href="?trang=tieu-chi&amp;che_do=them" target="_blank" rel="noopener">Tạo bộ tiêu chí (tab mới)</a>
            <button type="button" class="cancel" id="reload-question-rubrics">Tải lại danh sách bộ tiêu chí</button>
        </div>
        <p id="question-rubric-status" role="status"></p>
    <?php } ?>
    <input type="hidden" name="du_bieu_mau" value="1">
    <div class="actions">
        <?php if ($choLuu) { ?>
            <button name="thao_tac" value="luu">Lưu <?= $doiTuong ?></button>
            <?php if ($nhom && !$nhomDaDung && (!$cau || $soCauNhom === null || ($soCauNhom === 0 && count($cauCuaNhom) > 2))) { nutXoa(); } ?>
        <?php } ?>
        <?php if ($choSaoChep) { ?><button name="thao_tac" value="sao-chep">Lưu thành bản mới</button><?php } ?>
        <?php if ($cauDaDung && $coQuyen && !$truong['lua_chon']) { ?>
            <button name="thao_tac" value="luu-bo-mac-dinh" formnovalidate>Lưu bộ tiêu chí mặc định</button>
        <?php } ?>
        <a class="nut cancel" href="?trang=<?= hienThi($kho) ?>"><?= $choLuu || $choSaoChep ? 'Hủy' : 'Quay lại' ?></a>
    </div>
</form>
<script src="templates/assets/js/soan-cau.js" defer></script>
