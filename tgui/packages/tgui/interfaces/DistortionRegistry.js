import { Fragment } from 'inferno';
import { useBackend, useLocalState } from '../backend';
import {
  Box,
  Button,
  Dropdown,
  Flex,
  Icon,
  Input,
  LabeledList,
  NoticeBox,
  Section,
  Stack,
  Tabs,
  TextArea,
} from '../components';
import { Window } from '../layouts';

// A list of strings that are used in making the 4 text fields.
const TEXT_FIELDS = [
  ['visual', 'Visual description'],
  ['behavior', 'Behavior'],
  ['taboo', 'Taboo'],
  ['handling', 'Handling'],
];

const numbers = count => {
  const list = [];
  for (let i = 1; i <= count; i++) {
    list.push(String(i).padStart(2, '0'));
  }
  return list;
};

const pad = (number, size) => String(number).padStart(size, '0');
const plural = (count, word) => `${count} ${word}${count === 1 ? '' : 's'}`;

const fileTitle = distortion_file => `File ${pad(distortion_file.number, 4)}`
  + (distortion_file.name ? ` - ${distortion_file.name}` : '');

// This is a proc that takes all of the text in the distortion_file,
// and makes it into one long string. Then it checks if the search
// term can be found inside that long string.
const matchesSearch = (distortion_file, search) => {
  if (!search) {
    return true;
  }
  const text = [
    fileTitle(distortion_file),
    ...distortion_file.records.map(record => [
      record.name,
      `${record.risk}-${record.scale} ${record.sin}-${record.district}`,
      record.visual,
      record.behavior,
      record.taboo,
      record.handling,
      record.character,
      record.ckey,
      `round ${record.round}`,
    ].join(' ')),
  ].join(' ').toLowerCase();
  return text.includes(search.toLowerCase());
};

// Admin only. Deletes the record from the archive for good.
const RemoveButton = props => {
  const { act } = useBackend();
  return (
    <Button.Confirm
      color="bad"
      icon="trash"
      content="Remove"
      confirmContent="This cannot be undone. Remove?"
      onClick={() => act('remove', { entry: props.entry })} />
  );
};

const ArchiveRecord = props => {
  const { act, data } = useBackend();
  const { record, photos } = props;
  let cardClass = 'UdjatRecord';
  if (record.closed) {
    cardClass += ' UdjatRecord--closed';
  } else if (record.top) {
    cardClass += ' UdjatRecord--top';
  }
  const ids = `Record ${pad(record.number, 2)} - Entry ${pad(record.entry, 4)}`;
  if (record.locked) {
    return (
      <Box className={cardClass}>
        <Box className="UdjatRecord__head">
          <Icon name="lock" color="label" />
          {!!record.top && <Box inline className="UdjatBadge">TOP RECORD</Box>}
          <Box className="UdjatRecord__grow" />
          <Box className="UdjatLabel">{ids}</Box>
        </Box>
        {record.closed ? (
          <Box color="bad" textAlign="center" py={1.5}>
            Closed by {record.closed.by} in round {record.closed.round}. Cannot be unlocked.
          </Box>
        ) : (
          <Box textAlign="center" py={1.5}>
            <Box color="label" mb={1}>This record is locked.</Box>
            <Button
              icon="unlock"
              content={`Unlock for ${data.unlock_cost} ahn`}
              onClick={() => act('unlock', { entry: record.entry })} />
          </Box>
        )}
        {!!data.is_admin && (
          <Box className="UdjatRecord__foot">
            <Box className="UdjatRecord__grow" />
            <RemoveButton entry={record.entry} />
          </Box>
        )}
      </Box>
    );
  }
  const filed = [
    record.date,
    record.round ? `Round ${record.round}` : null,
    record.round_time,
  ].filter(part => part).join(' - ');
  const facts = [
    ['Author', `${record.character}${record.job ? `, ${record.job}` : ''}`],
    ['Filed', filed],
  ];
  if (data.is_admin) {
    facts.push(['ckey', record.ckey]);
    facts.push(['Photo ID', record.photo_id || 'none']);
  }
  const score = record.approvals - record.disapprovals;
  return (
    <Box className={cardClass}>
      <Box className="UdjatRecord__head">
        <Box className="UdjatCode">
          {record.risk}-{record.scale} {record.sin}-{record.district}-{pad(record.number, 2)}
        </Box>
        {!!record.top && <Box inline className="UdjatBadge">TOP RECORD</Box>}
        <Box className="UdjatRecord__grow" />
        <Box className="UdjatLabel">{ids}</Box>
      </Box>
      <Box className="UdjatRecord__body">
        {!!photos && (
          record.photo ? (
            <Box
              as="img"
              className="UdjatPhoto UdjatRecord__photo"
              src={`data:image/png;base64,${record.photo}`} />
          ) : (
            <Box className="UdjatRecord__photo UdjatRecord__nophoto">
              Photo not found
            </Box>
          )
        )}
        <Box className="UdjatRecord__main">
          <Box className="UdjatTitle">{record.name}</Box>
          <Box className="UdjatRecord__facts">
            {facts.map(([label, value]) => (
              <Fragment key={label}>
                <Box className="UdjatLabel">{label}</Box>
                <Box color={label === 'ckey' ? 'average' : 'white'}>{value}</Box>
              </Fragment>
            ))}
          </Box>
        </Box>
      </Box>
      <Box className="UdjatRecord__grid">
        {TEXT_FIELDS.map(([key, label]) => (
          <Box key={key} className="UdjatRecord__field">
            <Box className="UdjatLabel">{label}</Box>
            <Box style={{ whiteSpace: 'pre-wrap' }}>{record[key]}</Box>
          </Box>
        ))}
      </Box>
      <Box className="UdjatRecord__foot">
        {!record.closed && (
          <>
            <Button
              icon="thumbs-up"
              selected={record.my_vote === 1}
              disabled={!record.can_vote}
              tooltip={record.can_vote ? 'One vote per file. Click again to take it back.' : null}
              content={`Approve ${record.approvals}`}
              onClick={() => act('vote', { entry: record.entry, value: 1 })} />
            <Button
              icon="thumbs-down"
              selected={record.my_vote === -1}
              disabled={!record.can_vote}
              tooltip={record.can_vote ? 'One vote per file. Click again to take it back.' : null}
              content={`Disapprove ${record.disapprovals}`}
              onClick={() => act('vote', { entry: record.entry, value: -1 })} />
            <Box inline className="UdjatScore">
              SCORE {score > 0 ? '+' : ''}{score}
            </Box>
            {!record.can_vote && <Box inline color="label">Your own record.</Box>}
          </>
        )}
        {!!record.closed && (
          <Box color="bad">
            Closed by {record.closed.by} in round {record.closed.round}. Hidden from players.
          </Box>
        )}
        <Box className="UdjatRecord__grow" />
        {!!record.can_close && (
          <Button.Confirm
            color="bad"
            icon="times"
            content="Close"
            confirmContent="Hide from players?"
            onClick={() => act('close', { entry: record.entry })} />
        )}
        {!!data.is_admin && <RemoveButton entry={record.entry} />}
      </Box>
    </Box>
  );
};

// This is the page with all of the distortion_file, across all rounds.
const RegistryArchive = props => {
  const { act, data } = useBackend();
  const archive = data.archive || [];
  const [search, setSearch] = useLocalState('archive_search', '');
  const [sort, setSort] = useLocalState('archive_sort', 'Top rated first');
  if (!archive.length) {
    return <NoticeBox>The archive is empty.</NoticeBox>;
  }
  const shown = archive.filter(distortion_file => matchesSearch(distortion_file, search));
  const current = shown.find(distortion_file => distortion_file.number === data.viewed_file) || shown[0];
  const sorted = current ? [...current.records].sort((a, b) => (
    sort === 'Newest first' ? b.entry - a.entry : b.top - a.top || b.entry - a.entry
  )) : [];
  return (
    <Stack>
      <Stack.Item width="250px">
        <Section
          className="UdjatPanel"
          title="Files"
          buttons={<Box color="label">{shown.length} shown</Box>}>
          {!!data.is_admin && (
            <Button.Checkbox
              fluid
              mb={0.5}
              checked={data.sees_all}
              content="Admin: see all records"
              onClick={() => act('toggle_see_all')} />
          )}
          <Input
            fluid
            placeholder="Search names, codes, text"
            value={search}
            onInput={(e, value) => setSearch(value)} />
          {shown.map(distortion_file => {
            const closed = distortion_file.records.filter(record => record.closed).length;
            const open = distortion_file.records.length - closed;
            return (
              <Box
                key={distortion_file.number}
                className={'UdjatFile' + (distortion_file === current ? ' UdjatFile--selected' : '')}
                onClick={() => act('view_file', { number: distortion_file.number })}>
                <Box className="UdjatFile__head">
                  <Box className="UdjatFile__number">FILE {pad(distortion_file.number, 4)}</Box>
                  <Box className="UdjatFile__count">{open}</Box>
                </Box>
                <Box className="UdjatFile__name">{distortion_file.name || '(only closed records)'}</Box>
                <Box className="UdjatFile__meta">
                  {plural(open, 'record')}{closed ? `, ${closed} closed` : ''}
                </Box>
              </Box>
            );
          })}
          {!shown.length && (
            <Box color="label" mt={1}>No file matches that search.</Box>
          )}
        </Section>
      </Stack.Item>
      <Stack.Item grow basis={0}>
        {!!current && (
          <Section
            className="UdjatPanel"
            title={fileTitle(current)}
            buttons={(
              <Dropdown
                width="140px"
                options={['Top rated first', 'Newest first']}
                displayText={sort}
                onSelected={value => setSort(value)} />
            )}>
            {sorted.map(record => (
              <ArchiveRecord
                key={record.entry}
                record={record}
                photos={current.number === data.viewed_file} />
            ))}
          </Section>
        )}
      </Stack.Item>
    </Stack>
  );
};

const UdjatEye = props => {
  const { parts } = props;
  const partClass = (index, line) => {
    let name = 'UdjatEye__part';
    if (line) {
      name += ' UdjatEye__part--line';
    }
    if (parts[index]) {
      name += ' UdjatEye__part--filled';
    }
    return name;
  };
  return (
    <Box className="UdjatEye">
      <svg className="UdjatEye__rings" viewBox="0 0 112 112">
        <circle className="UdjatEye__ring UdjatEye__ring--outer" cx="56" cy="56" r="53" />
        <circle className="UdjatEye__ring UdjatEye__ring--inner" cx="56" cy="56" r="46" />
      </svg>
      <svg className="UdjatEye__eye" viewBox="0 0 200 124">
        <circle className={partClass(0)} cx="99" cy="59" r="20" />
        <path className={partClass(1)} d="M26 26 Q100 0 176 20 L174 31 Q100 13 30 37 Z" />
        <path className={partClass(2)} d="M122 42 Q150 46 172 58 Q150 70 122 76 Z" />
        <path className={partClass(3)} d="M34 62 Q52 49 76 42 L76 76 Q54 72 34 62 Z" />
        <path className={partClass(4, true)} d="M112 80 Q124 106 146 110 Q164 110 162 96 Q160 88 150 92" />
        <path className={partClass(5, true)} d="M90 82 L94 118" />
      </svg>
    </Box>
  );
};

const PART_NAMES = ['photograph', 'name and code', 'visual description', 'behavior', 'taboo', 'handling'];

export const DistortionRegistry = props => {
  const { act, data } = useBackend();
  const {
    photo,
    distortion_count,
    picture_ref,
    name_length,
    text_length,
    max_scale,
    max_district,
    record_number,
    chosen,
    suggested_name,
    file_number,
    file_records,
    round,
    archive_count,
    recorder,
    subject_count,
    photo_tiles,
    scribble,
  } = data;
  const subjects = data.subjects || [];
  const CODE_FIELDS = [
    ['risk', 'Risk', ['ZAYIN', 'TETH', 'HE', 'WAW', 'ALEPH']],
    ['scale', 'Scale', numbers(max_scale)],
    ['sin', 'Sin', ['IR Wrath', 'LU Lust', 'PI Sloth', 'GU Gluttony', 'TR Gloom', 'SU Pride', 'IN Envy']],
    ['district', 'District', numbers(max_district)],
  ];
  const [fields, setFields] = useLocalState(`fields-${picture_ref}`, {});
  const setField = (key, value) => setFields({ ...fields, [key]: value });
  const [tab, setTab] = useLocalState('tab', 'record');
  const ready = !!photo && !!chosen;
  const has = key => !!(fields[key] || '').trim();
  const parts = [
    ready,
    ready && has('name') && has('risk') && has('scale') && has('sin') && has('district'),
    ready && has('visual'),
    ready && has('behavior'),
    ready && has('taboo'),
    ready && has('handling'),
  ];
  const done = parts.filter(Boolean).length;
  const missing = PART_NAMES.filter((_, index) => !parts[index]);
  let status = 'Distortion present. No file yet; yours will be the first record.';
  if (!chosen) {
    status = 'Several Distortions in frame. Choose which one this record is for.';
  } else if (file_records) {
    status = `Distortion present. Its file has ${plural(file_records, 'record')}. Write your own record.`;
  }
  return (
    // The window size, and everything within it will be fitted into this size.
    // <Section title="Photograph"> is the section where we show the photograph.
    // If there is no photo, it will instead show the notice box.
    <Window width={860} height={680} theme="udjat">
      <Window.Content scrollable>
        <Section className="UdjatPanel">
          <Stack align="center">
            <Stack.Item>
              <UdjatEye parts={parts} />
            </Stack.Item>
            <Stack.Item grow basis={0}>
              <Box className="UdjatTitle">LCA UDJAT</Box>
              <Box color="label">
                {`DISTORTION REGISTRY // ROUND ${round} // ARCHIVE ${pad(archive_count, 4)} RECORDS`}
              </Box>
              {tab === 'record' && (
                <>
                  <Flex mt={1}>
                    {parts.map((_, index) => (
                      <Flex.Item
                        key={index}
                        grow={1}
                        basis={0}
                        mr={index < parts.length - 1 ? 0.5 : 0}
                        className={index < done ? 'UdjatSegment UdjatSegment--done' : 'UdjatSegment'} />
                    ))}
                  </Flex>
                  <Box color="label" mt={0.5}>
                    {'EYE INTEGRITY // '}<Box inline className="UdjatLabel">{done}/6</Box> PARTS
                  </Box>
                  <Box color="label">
                    {ready && missing.length > 0 && (
                      <>
                        STILL MISSING:{' '}
                        <Box inline className="UdjatLabel">{missing.join(', ').toUpperCase()}</Box>
                      </>
                    )}
                    {ready && !missing.length && (
                      <Box inline className="UdjatLabel">ALL PARTS RECORDED. READY TO COMMIT.</Box>
                    )}
                  </Box>
                </>
              )}
            </Stack.Item>
          </Stack>
        </Section>
        <Tabs>
          <Tabs.Tab
            icon="pen"
            selected={tab === 'record'}
            onClick={() => {
              setTab('record');
              act('tab_click');
            }}>
            New Record
          </Tabs.Tab>
          <Tabs.Tab
            icon="archive"
            selected={tab === 'archive'}
            onClick={() => {
              setTab('archive');
              act('tab_click');
            }}>
            Archive
          </Tabs.Tab>
        </Tabs>
        {tab === 'archive' && <RegistryArchive />}
        {tab === 'record' && (
          <Stack>
            <Stack.Item width="250px">
              <Section
                className="UdjatPanel"
                title="Photograph"
                buttons={!!photo_tiles && <Box color="label">{photo_tiles} tiles</Box>}>
                {photo ? (
                  <>
                    <Box
                      as="img"
                      className="UdjatPhoto"
                      // data:image/png;base64 directly translates the base64 string into an image.
                      // Copied from interfaces/EgoPurchaseConsole.js, line 299
                      src={`data:image/png;base64,${photo}`}
                      width="100%" />
                    <LabeledList>
                      <LabeledList.Item label="Subjects">{subject_count}</LabeledList.Item>
                      <LabeledList.Item label="Distortion" color="good">
                        {distortion_count > 1 ? `${distortion_count} present` : 'Present'}
                      </LabeledList.Item>
                      <LabeledList.Item label="File">
                        {!chosen && 'Choose a subject'}
                        {!!chosen && (file_records
                          ? `File ${pad(file_number, 4)}, ${plural(file_records, 'record')}`
                          : 'New file')}
                      </LabeledList.Item>
                      <LabeledList.Item label="Back">{scribble || 'Nothing written'}</LabeledList.Item>
                    </LabeledList>
                    <Box className="UdjatNote" mt={1}>{status}</Box>
                  </>
                ) : (
                  // What is shown before a photo is given.
                  <NoticeBox>Hand a photograph to the console.</NoticeBox>
                )}
              </Section>
            </Stack.Item>
            <Stack.Item grow basis={0}>
              <Section
                className="UdjatPanel"
                title="Record"
                buttons={ready && (
                  <Box color="label">File {pad(file_number, 4)}, record {pad(record_number, 2)}</Box>
                )}>
                {!photo && (
                  <Box color="label">Hand a photograph to the console to start a record.</Box>
                )}
                {subjects.length > 1 && (
                  <Box mb={1}>
                    <Box className="UdjatLabel" mb={0.5}>Which Distortion is this record for?</Box>
                    {subjects.map((subject, index) => (
                      <Button
                        key={index}
                        selected={chosen === index + 1}
                        onClick={() => act('choose', { index: index + 1 })}>
                        <Box
                          as="img"
                          src={`data:image/png;base64,${subject.icon}`}
                          width="48px"
                          style={{ imageRendering: 'pixelated', verticalAlign: 'middle' }} />
                        {' '}Subject {String.fromCharCode(65 + index)}:{' '}
                        {subject.records
                          ? `File ${pad(subject.file, 4)}, ${plural(subject.records, 'record')}`
                          : 'No file yet'}
                        {!!subject.known_as && `, known as ${subject.known_as}`}
                      </Button>
                    ))}
                  </Box>
                )}
                {ready && (
                  // If we have a photo, we show the record section.
                  // This is where the user can input the information about the distortion.
                  <>
                    <Box className="UdjatLabel">Recording as</Box>
                    <Box mb={1}>{recorder}</Box>
                    <Box className="UdjatLabel" mb={0.5}>Designation</Box>
                    <Input
                      fluid
                      maxLength={name_length}
                      placeholder={suggested_name ? `Top record calls it: ${suggested_name}` : 'Name the Distortion'}
                      value={fields.name || ''}
                      onInput={(e, value) => setField('name', value)} />
                    <Box className="UdjatCode" my={1}>
                      {fields.risk || '??'}-{fields.scale || '??'}
                      {' '}{fields.sin || '??'}-{fields.district || '??'}
                      -{pad(record_number, 2)}
                    </Box>
                    <Stack>
                      {CODE_FIELDS.map(([key, label, options]) => (
                        // This is where the user can select the code for the distortion
                        // Example: WAW-08-IR-20-02
                        <Stack.Item key={key} grow basis={0}>
                          <Box className="UdjatLabel" mb={0.5}>{label}</Box>
                          <Dropdown
                            width="100%"
                            options={options}
                            displayText={fields[key] || '--'}
                            onSelected={value => setField(key, value.split(' ')[0])} />
                        </Stack.Item>
                      ))}
                      <Stack.Item grow basis={0}>
                        <Box className="UdjatLabel" mb={0.5}>Record</Box>
                        <Box className="UdjatOutput">{pad(record_number, 2)}</Box>
                      </Stack.Item>
                    </Stack>
                    {[TEXT_FIELDS.slice(0, 2), TEXT_FIELDS.slice(2, 4)].map((row, rowIndex) => (
                      <Stack key={rowIndex} mt={1}>
                        {row.map(([key, label]) => (
                          <Stack.Item key={key} grow basis={0}>
                            <Box className="UdjatLabel" mb={0.5}>{label}</Box>
                            <TextArea
                              width="100%"
                              height="80px"
                              maxLength={text_length}
                              value={fields[key] || ''}
                              onInput={(e, value) => setField(key, value)} />
                          </Stack.Item>
                        ))}
                      </Stack>
                    ))}
                    <Button
                      mt={1}
                      icon="save"
                      content={`Commit record (${data.upload_cost} ahn, ID required)`}
                      onClick={() => act('commit', fields)} />
                  </>
                )}
              </Section>
            </Stack.Item>
          </Stack>
        )}
      </Window.Content>
    </Window>
  );
};
