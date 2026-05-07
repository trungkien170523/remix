// SPDX-License-Identifier: MIT
pragma solidity ^0.8.10;

contract BatThamBaiTapLon {
    address public giangVien;

    struct BaiTap {
        uint maSo;
        string tenBaiTap;
        bool tonTai;
    }

    struct KetQuaBatTham {
        address taiKhoan;
        uint maSoBaiTap;
        string tenBaiTap;
        uint thoiGianBatTham;
        bool daBatTham;
    }

    mapping(uint => BaiTap) private danhSachBaiTap;
    uint[] private danhSachMaSoBaiTap;

    mapping(address => KetQuaBatTham) private ketQuaTheoTaiKhoan;

    event DaThemBaiTap(uint maSo, string tenBaiTap);
    event DaXoaBaiTap(uint maSo);

    event DaBatThamNgauNhien(
        address indexed taiKhoan,
        uint maSoBaiTap,
        string tenBaiTap,
        uint thoiGianBatTham
    );

    error ChiGiangVienMoiDuocThucHien();
    error BaiTapDaTonTai();
    error BaiTapKhongTonTai();
    error ChuaCoBaiTapNao();
    error DaBatThamRoi();
    error ChuaBatTham();

    constructor() {
        giangVien = msg.sender;
    }

    modifier chiGiangVien() {
        if (msg.sender != giangVien) {
            revert ChiGiangVienMoiDuocThucHien();
        }
        _;
    }

    // Thêm bài tập lớn
    function themBaiTap(uint maSo, string memory tenBaiTap) public chiGiangVien {
        if (danhSachBaiTap[maSo].tonTai) {
            revert BaiTapDaTonTai();
        }

        danhSachBaiTap[maSo] = BaiTap({
            maSo: maSo,
            tenBaiTap: tenBaiTap,
            tonTai: true
        });

        danhSachMaSoBaiTap.push(maSo);

        emit DaThemBaiTap(maSo, tenBaiTap);
    }

    // Xóa bài tập lớn
    function xoaBaiTap(uint maSo) public chiGiangVien {
        if (!danhSachBaiTap[maSo].tonTai) {
            revert BaiTapKhongTonTai();
        }

        delete danhSachBaiTap[maSo];

        for (uint i = 0; i < danhSachMaSoBaiTap.length; i++) {
            if (danhSachMaSoBaiTap[i] == maSo) {
                danhSachMaSoBaiTap[i] = danhSachMaSoBaiTap[
                    danhSachMaSoBaiTap.length - 1
                ];
                danhSachMaSoBaiTap.pop();
                break;
            }
        }

        emit DaXoaBaiTap(maSo);
    }

    // Xem số lượng bài tập
    function laySoLuongBaiTap() public view returns (uint) {
        return danhSachMaSoBaiTap.length;
    }

    // Liệt kê bài tập theo vị trí
    function lietKeBaiTapTheoViTri(uint viTri)
        public
        view
        returns (uint maSo, string memory tenBaiTap)
    {
        uint maSoBaiTap = danhSachMaSoBaiTap[viTri];
        BaiTap memory baiTap = danhSachBaiTap[maSoBaiTap];

        return (baiTap.maSo, baiTap.tenBaiTap);
    }

    // Xem bài tập theo mã số
    function xemBaiTap(uint maSo)
        public
        view
        returns (uint, string memory)
    {
        if (!danhSachBaiTap[maSo].tonTai) {
            revert BaiTapKhongTonTai();
        }

        BaiTap memory baiTap = danhSachBaiTap[maSo];

        return (baiTap.maSo, baiTap.tenBaiTap);
    }

    // Bắt thăm ngẫu nhiên
    function batThamNgauNhien() public {
        if (danhSachMaSoBaiTap.length == 0) {
            revert ChuaCoBaiTapNao();
        }

        if (ketQuaTheoTaiKhoan[msg.sender].daBatTham) {
            revert DaBatThamRoi();
        }

        uint chiSoNgauNhien = uint(
            keccak256(
                abi.encodePacked(
                    block.timestamp,
                    block.prevrandao,
                    msg.sender,
                    danhSachMaSoBaiTap.length
                )
            )
        ) % danhSachMaSoBaiTap.length;

        uint maSoBaiTap = danhSachMaSoBaiTap[chiSoNgauNhien];
        BaiTap memory baiTap = danhSachBaiTap[maSoBaiTap];

        ketQuaTheoTaiKhoan[msg.sender] = KetQuaBatTham({
            taiKhoan: msg.sender,
            maSoBaiTap: baiTap.maSo,
            tenBaiTap: baiTap.tenBaiTap,
            thoiGianBatTham: block.timestamp,
            daBatTham: true
        });

        emit DaBatThamNgauNhien(
            msg.sender,
            baiTap.maSo,
            baiTap.tenBaiTap,
            block.timestamp
        );
    }

    // Tra cứu bằng địa chỉ tài khoản sinh viên
    function traCuuTheoTaiKhoan(address taiKhoan)
        public
        view
        returns (
            address,
            uint,
            string memory,
            uint
        )
    {
        if (!ketQuaTheoTaiKhoan[taiKhoan].daBatTham) {
            revert ChuaBatTham();
        }

        KetQuaBatTham memory ketQua = ketQuaTheoTaiKhoan[taiKhoan];

        return (
            ketQua.taiKhoan,
            ketQua.maSoBaiTap,
            ketQua.tenBaiTap,
            ketQua.thoiGianBatTham
        );
    }

    // Tự xem kết quả của chính mình
    function xemKetQuaCuaToi()
        public
        view
        returns (
            address,
            uint,
            string memory,
            uint
        )
    {
        if (!ketQuaTheoTaiKhoan[msg.sender].daBatTham) {
            revert ChuaBatTham();
        }

        KetQuaBatTham memory ketQua = ketQuaTheoTaiKhoan[msg.sender];

        return (
            ketQua.taiKhoan,
            ketQua.maSoBaiTap,
            ketQua.tenBaiTap,
            ketQua.thoiGianBatTham
        );
    }
}