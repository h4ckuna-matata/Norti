from app.services.hashtags import extract_hashtags


def test_polish_letters_and_lowercase():
    assert extract_hashtags("Szkic #Łódź i #żółć") == ["łódź", "żółć"]


def test_dedupe_keeps_first_order():
    assert extract_hashtags("#b #a #B #a") == ["b", "a"]


def test_max_ten():
    text = " ".join(f"#t{i}" for i in range(15))
    assert extract_hashtags(text) == [f"t{i}" for i in range(10)]


def test_length_cap_and_no_tags():
    assert extract_hashtags("#" + "x" * 60) == ["x" * 50]
    assert extract_hashtags("no tags # here") == []
