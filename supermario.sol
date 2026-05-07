// SPDX-License-Identifier: MIT
pragma solidity ^0.8.10;

contract MoPhongGiaoDichNganHang {
    address public chuHopDong;

    // Lưu số dư của từng tài khoản
    mapping(address => uint) private soDu;

    // Sự kiện khi nạp tiền
    event DaNapTien(
        address indexed taiKhoan,
        uint soTien,
        uint soDuMoi
    );

    // Sự kiện khi rút tiền
    event DaRutTien(
        address indexed taiKhoan,
        uint soTien,
        uint soDuMoi
    );

    // Sự kiện khi chuyển tiền
    event DaChuyenTien(
        address indexed nguoiGui,
        address indexed nguoiNhan,
        uint soTien,
        uint soDuNguoiGui,
        uint soDuNguoiNhan
    );

    // Các lỗi tùy chỉnh
    error SoTienKhongHopLe();
    error SoDuKhongDu();
    error NguoiNhanKhongHopLe();

    constructor() {
        chuHopDong = msg.sender;
    }

    // Xem số dư của tài khoản đang gọi hàm
    function xemSoDuCuaToi() public view returns (uint) {
        return soDu[msg.sender];
    }

    // Xem số dư của một tài khoản bất kỳ
    function xemSoDu(address taiKhoan) public view returns (uint) {
        return soDu[taiKhoan];
    }

    // Nạp tiền vào tài khoản
    function napTien(uint soTien) public {
        if (soTien == 0) {
            revert SoTienKhongHopLe();
        }

        soDu[msg.sender] += soTien;

        emit DaNapTien(
            msg.sender,
            soTien,
            soDu[msg.sender]
        );
    }

    // Rút tiền khỏi tài khoản
    function rutTien(uint soTien) public {
        if (soTien == 0) {
            revert SoTienKhongHopLe();
        }

        if (soDu[msg.sender] < soTien) {
            revert SoDuKhongDu();
        }

        soDu[msg.sender] -= soTien;

        emit DaRutTien(
            msg.sender,
            soTien,
            soDu[msg.sender]
        );
    }

    // Chuyển tiền sang tài khoản khác
    function chuyenTien(address nguoiNhan, uint soTien) public {
        if (nguoiNhan == address(0)) {
            revert NguoiNhanKhongHopLe();
        }

        if (nguoiNhan == msg.sender) {
            revert NguoiNhanKhongHopLe();
        }

        if (soTien == 0) {
            revert SoTienKhongHopLe();
        }

        if (soDu[msg.sender] < soTien) {
            revert SoDuKhongDu();
        }

        soDu[msg.sender] -= soTien;
        soDu[nguoiNhan] += soTien;

        emit DaChuyenTien(
            msg.sender,
            nguoiNhan,
            soTien,
            soDu[msg.sender],
            soDu[nguoiNhan]
        );
    }
}