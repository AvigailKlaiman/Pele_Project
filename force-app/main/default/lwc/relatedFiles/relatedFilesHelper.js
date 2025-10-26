import downloadlabel from '@salesforce/label/c.Download';
import previewlabel from '@salesforce/label/c.Preview';
import deletelabel from '@salesforce/label/c.Delete';
import titlelabel from '@salesforce/label/c.ContentManagerTitle';
import createdBylabel from '@salesforce/label/c.Created_By';
import fileTitlelabel from '@salesforce/label/c.FileTitle';

import confirmDeletelabel from '@salesforce/label/c.Confirm_Delete';
import confirmDeleteBodylabel from '@salesforce/label/c.ConfurmDeleteBody';
import confirmDeleteAns from '@salesforce/label/c.ConfurmDeleteAns';

import tableColTitlelabel from '@salesforce/label/c.TableColTitle';
import tableColCreatedBylabel from '@salesforce/label/c.TableColCreatedBy';
import tableColDatelabel from '@salesforce/label/c.TableColDate';

const labels = {
    titlelabel,
    createdBylabel,
    fileTitlelabel,
    confirmDeletelabel,
    confirmDeleteBodylabel,
    confirmDeleteAns
};

const columns = [
    {
        label: tableColTitlelabel, fieldName: 'Title',
        cellAttributes: {
            iconName: { fieldName: 'icon' }, iconPosition: 'left', alignment: 'righ'
        }
    },
    {
        label: tableColCreatedBylabel, fieldName: 'CREATED_BY', wrapText: true,
        cellAttributes: {
            iconName: 'standard:user', iconPosition: 'left'
        },

    },
    { label: tableColDatelabel, fieldName: 'createdDate', wrapText: true},
    {
        label: previewlabel, type: 'button', typeAttributes: {
            label: '', name: 'Preview', variant: "bare-inverse",
            iconName: 'utility:preview', cellAttributes: {class: 'files-table'}
        }
    },
    {
        label: downloadlabel, type: 'button', typeAttributes: {
            label: '', name: 'Download', iconName: 'utility:download', variant: "bare-inverse",
            cellAttributes: {class: 'files-table'}
        }
    },
    {
        label: deletelabel, type: 'button',fieldName:'delete', typeAttributes: {
            label: '', name: 'Delete', iconName: 'utility:delete', variant: "bare-inverse",
            cellAttributes: {class: {fieldName : 'cssClass'}, alignment: 'center'}
        }
    }
];


export { columns, labels };