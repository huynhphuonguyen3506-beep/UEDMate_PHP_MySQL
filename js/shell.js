
/* =====================================================
   ĐIỀU HƯỚNG VÀ TIỆN ÍCH GIAO DIỆN DÙNG CHUNG
   Không quyết định quyền truy cập.
===================================================== */

(function () {
    'use strict';

    // =================================================
    // 1. DANH SÁCH CÁC TRANG
    // =================================================

    const pages = [
        ['index.html', 'Trang chủ'],
        ['lo-trinh.html', 'Lộ trình'],
        ['phong-ban.html', 'Phòng ban'],
        ['ban-do.html', 'Bản đồ'],
        ['ktx.html', 'KTX'],
        ['so-tay.html', 'Học vụ'],
        ['tinh-gpa.html', 'GPA']
    ];

    // Xác định trang hiện tại
    const current = location.pathname.split('/').pop() || 'index.html';

    // Tạo danh sách liên kết điều hướng
    const links = pages
        .map(([url, label]) => `
            <a href="${url}" ${current === url ? 'aria-current="page"' : ''}>
                ${label}
            </a>
        `)
        .join('');

    // Các liên kết dành riêng cho người dùng và Admin
    
    const userLinks = `
        <a href="admin.html" data-admin-only hidden>
            Quản trị
        </a>
    `;


    // =================================================
    // 2. TẠO HEADER
    // =================================================

    const head = document.getElementById('site-header');

    if (head) {
        head.innerHTML = `
            <a class="skip-link" href="#main">
                Đi tới nội dung
            </a>

            <header class="site-header">

                <div class="container header-inner">

                    <!-- LOGO -->
                    <a class="brand" href="index.html">
                        <span class="brand-mark">U</span>

                        <span>
                            UED<span style="color:#d98a00">Mate</span>
                        </span>
                    </a>

                    <!-- MENU CHÍNH -->
                    <nav
                        class="nav-links"
                        aria-label="Điều hướng chính"
                    >
                        ${links}
                        ${userLinks}
                    </nav>

                    <!-- CÁC NÚT TÀI KHOẢN -->
                    <div class="nav-actions">

                        <a
                            href="dang-nhap.html"
                            class="btn btn-sm btn-outline"
                            data-guest-only
                        >
                            Đăng nhập
                        </a>

                        <a
                            href="dang-ky.html"
                            class="btn btn-sm btn-accent"
                            data-guest-only
                        >
                            Đăng ký
                        </a>

                        <a
                            href="dashboard.html"
                            class="btn btn-sm btn-outline"
                            data-user-only
                            hidden
                        >
                            Trang cá nhân
                        </a>

                        <button
                            type="button"
                            class="btn btn-sm btn-ghost"
                            data-signout
                            data-user-only
                            hidden
                        >
                            Đăng xuất
                        </button>

                    </div>

                    <!-- NÚT MENU ĐIỆN THOẠI -->
                    <button
                        class="nav-toggle"
                        type="button"
                        aria-label="Mở hoặc đóng menu"
                        aria-expanded="false"
                        aria-controls="mobile-menu"
                        data-menu-toggle
                    >
                        ☰
                    </button>

                </div>

                <!-- MENU TRÊN ĐIỆN THOẠI -->
                <nav
                    id="mobile-menu"
                    class="container mobile-menu"
                    aria-label="Điều hướng điện thoại"
                    data-mobile-menu
                    hidden
                >
                    ${links}
                    ${userLinks}

                    <a href="dang-nhap.html" data-guest-only>
                        Đăng nhập
                    </a>

                    <a href="dang-ky.html" data-guest-only>
                        Đăng ký
                    </a>

                    <a href="dashboard.html" data-user-only hidden>
                        Trang cá nhân
                    </a>

                    <button
                        type="button"
                        class="btn btn-sm btn-outline"
                        data-signout
                        data-user-only
                        hidden
                    >
                        Đăng xuất
                    </button>

                </nav>

            </header>
        `;
    }


    // =================================================
    // 3. TẠO FOOTER
    // =================================================

    const foot = document.getElementById('site-footer');

    if (foot) {
        foot.innerHTML = `
            <footer class="site-footer">

                <div class="container footer-inner">

                    <!-- THÔNG TIN DỰ ÁN -->
                    <div>
                        <a href="index.html" class="brand">
                            <span class="brand-mark">U</span>
                            UEDMate
                        </a>

                        <p class="mb-0 mt-1">
                            Đồng hành cùng tân sinh viên UED.
                        </p>
                    </div>

                    <!-- WEBSITE TRƯỜNG -->
                    <div>
                        <p class="mb-1">
                            Dự án hỗ trợ tra cứu thông tin.
                        </p>

                        <a
                            href="https://ued.udn.vn/"
                            target="_blank"
                            rel="noopener noreferrer"
                        >
                            Website chính thức của Trường ↗
                        </a>
                    </div>

                </div>

            </footer>
        `;
    }


    // =================================================
    // 4. XỬ LÝ ẢNH BỊ LỖI
    // Thay ảnh lỗi bằng ảnh minh họa.
    // Không dùng onerror inline.
    // =================================================

    document.addEventListener('error', (event) => {

        const el = event.target;

        if (
            el instanceof HTMLImageElement &&
            el.dataset.fallback !== 'used'
        ) {
            el.dataset.fallback = 'used';
            el.src = 'assets/placeholder.svg';
        }

    }, true);


    // =================================================
    // 5. CẬP NHẬT MENU THEO TRẠNG THÁI ĐĂNG NHẬP
    // =================================================

    async function refreshNavigation() {

        const U = window.UEDMate;

        // Không xử lý nếu mở file trực tiếp hoặc chưa có kết nối
        if (
            location.protocol === 'file:' ||
            !U?.client ||
            !U.auth
        ) {
            return;
        }

        try {

            // Kiểm tra phiên đăng nhập
            const { data, error } = await U.client.auth.getSession();

            if (error || !data.session?.user) {
                return;
            }

            // Ẩn các nút dành cho khách
            document.querySelectorAll('[data-guest-only]')
                .forEach(element => {
                    element.hidden = true;
                });

            // Hiện các nút dành cho người đã đăng nhập
            document.querySelectorAll('[data-user-only]')
                .forEach(element => {
                    element.hidden = false;
                });

            // Lấy thông tin hồ sơ người dùng
            const profile = await U.auth.getProfile(
                data.session.user.id
            );

            // Nếu là Admin thì hiện nút Quản trị
            if (profile.role === 'admin') {

                document.querySelectorAll('[data-admin-only]')
                    .forEach(element => {
                        element.hidden = false;
                    });

            }

        } catch (_) {

            // Trang chính vẫn xem được khi mất kết nối.

        }
    }


    // =================================================
    // 6. XỬ LÝ ĐĂNG XUẤT
    // =================================================

    document.addEventListener('click', async (event) => {

        const button = event.target.closest('[data-signout]');

        if (!button || !window.UEDMate?.auth) {
            return;
        }

        // Vô hiệu hóa nút trong lúc đăng xuất
        button.disabled = true;

        try {

            await window.UEDMate.auth.signOut();

        } catch (error) {

            alert(`Không thể đăng xuất: ${error.message}`);

            button.disabled = false;

        }

    });


    // Gọi cập nhật điều hướng
    refreshNavigation();


    // =================================================
    // 7. CÁC TIỆN ÍCH GIAO DIỆN DÙNG CHUNG
    // =================================================

    window.UEDUI = {

        // Hiển thị thông báo lỗi
        error(element, error) {

            if (element) {

                element.className = 'alert alert-error';
                element.hidden = false;

                element.textContent = `
                    Không thể tải dữ liệu: ${
                        error?.message || 'Vui lòng thử lại.'
                    }
                `;

            }

        },


        // Hiển thị trạng thái đang tải
        loading(element) {

            if (element) {

                element.innerHTML = `
                    <div class="empty-state">
                        <span
                            class="spinner"
                            aria-hidden="true"
                        ></span>

                        Đang tải dữ liệu…
                    </div>
                `;

            }

        },


        // Hiển thị trạng thái không có dữ liệu
        empty(text) {

            return `
                <div class="empty-state">
                    ${window.UEDMate.escapeHtml(text)}
                </div>
            `;

        },


        // Lấy danh sách dữ liệu từ bảng
        async rows(table, columns = '*') {

            const { data, error } = await window.UEDMate.client
                .from(table)
                .select(columns);

            if (error) {
                throw error;
            }

            return data || [];

        },


        // Chuyển danh sách thành Map theo ID
        byId(rows) {

            return new Map(
                rows.map(row => [
                    String(row.id),
                    row
                ])
            );

        }

    };

}());
