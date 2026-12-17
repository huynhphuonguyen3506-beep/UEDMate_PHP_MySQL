/* Danh sách điểm cho giao diện; tuyến chỉ do API trả sau khi công bố. */
(function(root){
  const data = {
  "version": 2,
  "status": "nodes_only",
  "unit": "relative_image",
  "imageWidth": 1163,
  "imageHeight": 827,
  "nodes": [
    {
      "id": "A",
      "code": "A",
      "name": "Tòa nhà Khai Sáng",
      "x": 520,
      "y": 392,
      "type": "building",
      "roomCode": "A"
    },
    {
      "id": "A1",
      "code": "A1",
      "name": "Giảng đường Khai Tâm",
      "x": 425,
      "y": 532,
      "type": "building",
      "roomCode": "A1"
    },
    {
      "id": "A2",
      "code": "A2",
      "name": "Tòa nhà Khai Trí",
      "x": 608,
      "y": 532,
      "type": "building",
      "roomCode": "A2"
    },
    {
      "id": "A5",
      "code": "A5",
      "name": "Giảng đường Khuê Văn / Hội trường Hữu Nghị",
      "x": 520,
      "y": 256,
      "type": "building",
      "roomCode": "A5"
    },
    {
      "id": "A6",
      "code": "A6",
      "name": "Giảng đường Đoàn Kết",
      "x": 365,
      "y": 300,
      "type": "building",
      "roomCode": "A6"
    },
    {
      "id": "B1",
      "code": "B1",
      "name": "Tòa nhà Khát Vọng",
      "x": 1057,
      "y": 395,
      "type": "building",
      "roomCode": "B1"
    },
    {
      "id": "B2",
      "code": "B2",
      "name": "Tòa nhà Sáng Tạo",
      "x": 1032,
      "y": 395,
      "type": "building",
      "roomCode": "B2"
    },
    {
      "id": "B3",
      "code": "B3",
      "name": "Giảng đường Khám Phá",
      "x": 985,
      "y": 264,
      "type": "building",
      "roomCode": "B3"
    },
    {
      "id": "B4",
      "code": "B4",
      "name": "Giảng đường Tri Thức",
      "x": 759,
      "y": 249,
      "type": "building",
      "roomCode": null
    },
    {
      "id": "C1",
      "code": "C1",
      "name": "Tòa nhà Ước Mơ / Trung tâm học liệu và CNTT",
      "x": 126,
      "y": 255,
      "type": "building",
      "roomCode": null
    },
    {
      "id": "C2",
      "code": "C2",
      "name": "Tòa nhà Chinh Phục",
      "x": 409,
      "y": 157,
      "type": "building",
      "roomCode": "TDTT"
    },
    {
      "id": "C3",
      "code": "C3",
      "name": "Tòa nhà Cân Bằng",
      "x": 632,
      "y": 150,
      "type": "building",
      "roomCode": "C3"
    },
    {
      "id": "D",
      "code": "D / C4",
      "name": "Giảng đường Sắc Màu",
      "x": 103,
      "y": 484,
      "type": "building",
      "roomCode": "C4"
    },
    {
      "id": "TX",
      "code": "N1 / TX",
      "name": "Ký túc xá Thanh Xuân",
      "x": 185,
      "y": 121,
      "type": "building",
      "roomCode": "TX"
    },
    {
      "id": "KN",
      "code": "N2 / KN",
      "name": "Ký túc xá Kết Nối",
      "x": 105,
      "y": 194,
      "type": "building",
      "roomCode": "KN"
    },
    {
      "id": "NT",
      "code": "N3 / NT",
      "name": "Ký túc xá Nghĩa Tình",
      "x": 105,
      "y": 345,
      "type": "building",
      "roomCode": "NT"
    },
    {
      "id": "G1",
      "code": "G1",
      "name": "Cổng chính",
      "x": 515,
      "y": 577,
      "type": "gate",
      "roomCode": null
    },
    {
      "id": "G2",
      "code": "G2",
      "name": "Cổng sinh viên / cổng giảng đường",
      "x": 1050,
      "y": 577,
      "type": "gate",
      "roomCode": null
    },
    {
      "id": "G3",
      "code": "G3",
      "name": "Cổng ký túc xá",
      "x": 115,
      "y": 577,
      "type": "gate",
      "roomCode": null
    },
    {
      "id": "N01",
      "code": "N01",
      "name": "Điểm rẽ N01",
      "x": 115,
      "y": 548,
      "type": "junction",
      "roomCode": null
    },
    {
      "id": "N02",
      "code": "N02",
      "name": "Điểm rẽ N02",
      "x": 385,
      "y": 548,
      "type": "junction",
      "roomCode": null
    },
    {
      "id": "N03",
      "code": "N03",
      "name": "Điểm rẽ N03",
      "x": 425,
      "y": 548,
      "type": "junction",
      "roomCode": null
    },
    {
      "id": "N04",
      "code": "N04",
      "name": "Điểm rẽ N04",
      "x": 515,
      "y": 548,
      "type": "junction",
      "roomCode": null
    },
    {
      "id": "N05",
      "code": "N05",
      "name": "Điểm rẽ N05",
      "x": 608,
      "y": 548,
      "type": "junction",
      "roomCode": null
    },
    {
      "id": "N06",
      "code": "N06",
      "name": "Điểm rẽ N06",
      "x": 670,
      "y": 548,
      "type": "junction",
      "roomCode": null
    },
    {
      "id": "N07",
      "code": "N07",
      "name": "Điểm rẽ N07",
      "x": 1035,
      "y": 548,
      "type": "junction",
      "roomCode": null
    },
    {
      "id": "N08",
      "code": "N08",
      "name": "Điểm rẽ N08",
      "x": 1050,
      "y": 548,
      "type": "junction",
      "roomCode": null
    },
    {
      "id": "N09",
      "code": "N09",
      "name": "Điểm rẽ N09",
      "x": 385,
      "y": 270,
      "type": "junction",
      "roomCode": null
    },
    {
      "id": "N10",
      "code": "N10",
      "name": "Điểm rẽ N10",
      "x": 460,
      "y": 270,
      "type": "junction",
      "roomCode": null
    },
    {
      "id": "N11",
      "code": "N11",
      "name": "Điểm rẽ N11",
      "x": 570,
      "y": 270,
      "type": "junction",
      "roomCode": null
    },
    {
      "id": "N12",
      "code": "N12",
      "name": "Điểm rẽ N12",
      "x": 650,
      "y": 270,
      "type": "junction",
      "roomCode": null
    },
    {
      "id": "N13",
      "code": "N13",
      "name": "Điểm rẽ N13",
      "x": 759,
      "y": 270,
      "type": "junction",
      "roomCode": null
    },
    {
      "id": "N14",
      "code": "N14",
      "name": "Điểm rẽ N14",
      "x": 985,
      "y": 270,
      "type": "junction",
      "roomCode": null
    },
    {
      "id": "N15",
      "code": "N15",
      "name": "Điểm rẽ N15",
      "x": 1035,
      "y": 488,
      "type": "junction",
      "roomCode": null
    },
    {
      "id": "N16",
      "code": "N16",
      "name": "Điểm rẽ N16",
      "x": 1050,
      "y": 280,
      "type": "junction",
      "roomCode": null
    },
    {
      "id": "N17",
      "code": "N17",
      "name": "Điểm rẽ N17",
      "x": 1035,
      "y": 395,
      "type": "junction",
      "roomCode": null
    },
    {
      "id": "N18",
      "code": "N18",
      "name": "Điểm rẽ N18",
      "x": 365,
      "y": 270,
      "type": "junction",
      "roomCode": null
    },
    {
      "id": "N19",
      "code": "N19",
      "name": "Điểm rẽ N19",
      "x": 365,
      "y": 161,
      "type": "junction",
      "roomCode": null
    },
    {
      "id": "N20",
      "code": "N20",
      "name": "Điểm rẽ N20",
      "x": 409,
      "y": 161,
      "type": "junction",
      "roomCode": null
    },
    {
      "id": "N21",
      "code": "N21",
      "name": "Điểm rẽ N21",
      "x": 650,
      "y": 155,
      "type": "junction",
      "roomCode": null
    },
    {
      "id": "N23",
      "code": "N23",
      "name": "Điểm rẽ N23",
      "x": 115,
      "y": 484,
      "type": "junction",
      "roomCode": null
    },
    {
      "id": "N24",
      "code": "N24",
      "name": "Điểm rẽ N24",
      "x": 115,
      "y": 255,
      "type": "junction",
      "roomCode": null
    },
    {
      "id": "N25",
      "code": "N25",
      "name": "Điểm rẽ N25",
      "x": 115,
      "y": 121,
      "type": "junction",
      "roomCode": null
    },
    {
      "id": "N26",
      "code": "N26",
      "name": "Điểm rẽ N26",
      "x": 460,
      "y": 397,
      "type": "junction",
      "roomCode": null
    },
    {
      "id": "N27",
      "code": "N27",
      "name": "Điểm rẽ N27",
      "x": 460,
      "y": 548,
      "type": "junction",
      "roomCode": null
    },
    {
      "id": "N28",
      "code": "N28",
      "name": "Điểm rẽ N28",
      "x": 570,
      "y": 397,
      "type": "junction",
      "roomCode": null
    },
    {
      "id": "N29",
      "code": "N29",
      "name": "Điểm rẽ N29",
      "x": 570,
      "y": 548,
      "type": "junction",
      "roomCode": null
    },
    {
      "id": "N31",
      "code": "N31",
      "name": "Điểm rẽ N31",
      "x": 295,
      "y": 121,
      "type": "junction",
      "roomCode": null
    },
    {
      "id": "N32",
      "code": "N32",
      "name": "Điểm rẽ N32",
      "x": 295,
      "y": 161,
      "type": "junction",
      "roomCode": null
    },
    {
      "id": "N33",
      "code": "N33",
      "name": "Điểm rẽ N33",
      "x": 115,
      "y": 194,
      "type": "junction",
      "roomCode": null
    },
    {
      "id": "N34",
      "code": "N34",
      "name": "Điểm rẽ N34",
      "x": 115,
      "y": 345,
      "type": "junction",
      "roomCode": null
    }
  ],
  "edges": []
};
  if(typeof module!=="undefined" && module.exports) module.exports=data;
  else root.UED_ASTAR_GRAPH=data;
}(typeof globalThis!=="undefined" ? globalThis : this));
