.pragma library

function toggle(values, id) {
    return values.includes(id) ? values.filter(value => value !== id) : [...values, id];
}

function swap(values, id, neighbor) {
    if (!values.includes(id) || !values.includes(neighbor))
        return values;
    return values.map(value => value === id ? neighbor : value === neighbor ? id : value);
}
