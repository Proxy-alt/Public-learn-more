// The library page works without this file: Skerry renders every game as a link.
// This adds search, "Jump back in" and a placeholder for images that fail to load.

const OTHER_SERVER = "https://hypackelcloudflare.pages.dev";

document.addEventListener(
	"error",
	(event) => {
		if (event.target.classList?.contains("app-image")) {
			event.target.src = "https://dummyimage.com/600x400/1c1c1c/ffffff&text=No+Image";
		}
	},
	true,
);

// Search

function setUpSearch() {
	const input = document.getElementById("searchInput");
	const noResults = document.getElementById("noResults");
	const cards = [...document.querySelectorAll("#app-list .app-card")];

	const search = () => {
		const term = input.value.trim().toLowerCase();
		let matches = 0;
		for (const card of cards) {
			const matched = `${card.dataset.name} ${card.dataset.tags}`.toLowerCase().includes(term);
			card.hidden = !matched;
			if (matched) matches++;
		}
		noResults.hidden = matches > 0;

		// Keep the search in the address, so it can be shared and survives going back
		const url = new URL(window.location.href);
		if (term) {
			url.searchParams.set("q", input.value.trim());
		} else {
			url.searchParams.delete("q");
		}
		history.replaceState(null, "", url);
	};

	input.hidden = false;
	input.value = new URLSearchParams(window.location.search).get("q") ?? "";
	input.addEventListener("input", search);
	search();
}

// Jump back in

function getRecentPlays() {
	return JSON.parse(localStorage.getItem("recentPlays") ?? "[]");
}

function logGameClick(name) {
	const plays = getRecentPlays().filter((play) => play !== name);
	plays.unshift(name);
	localStorage.setItem("recentPlays", JSON.stringify(plays.slice(0, 10)));
}

function createRecentItem(game) {
	const item = document.createElement("a");
	item.className = "game-item";
	item.href = `/play/?${encodeURIComponent(game.name)}`;
	item.addEventListener("click", () => logGameClick(game.name));

	const image = document.createElement("img");
	image.src = game.OnOtherServer ? OTHER_SERVER + game.imageSrc : game.imageSrc;
	image.alt = "";
	image.className = "app-image";

	const name = document.createElement("span");
	name.className = "overlay";
	name.textContent = game.name;

	item.append(image, name);
	return item;
}

async function showRecentPlays() {
	const plays = getRecentPlays();
	if (plays.length === 0) return;

	const games = await fetch("/index.json").then((response) => response.json());
	const row = document.getElementById("recentPlaysContainer");
	for (const play of plays) {
		const game = games.find((candidate) => candidate.name === play);
		if (game) row.append(createRecentItem(game));
	}
	if (row.children.length === 0) return;
	document.querySelector(".recent").hidden = false;

	const previous = document.querySelector(".prev-button");
	const next = document.querySelector(".next-button");
	previous.addEventListener("click", () => { row.scrollLeft -= row.clientWidth; });
	next.addEventListener("click", () => { row.scrollLeft += row.clientWidth; });
	row.addEventListener("scroll", () => { previous.hidden = row.scrollLeft <= 0; });
}

document.addEventListener("click", (event) => {
	const card = event.target.closest?.("#app-list .app-card");
	if (card) logGameClick(card.dataset.name);
});

document.addEventListener("DOMContentLoaded", () => {
	setUpSearch();
	showRecentPlays().catch((error) => console.error("Error loading recent plays:", error));
});
